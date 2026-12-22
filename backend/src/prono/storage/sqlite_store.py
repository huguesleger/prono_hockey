import json
import sqlite3
from collections.abc import Iterable, Iterator
from contextlib import contextmanager
from datetime import UTC, datetime
from importlib import resources
from pathlib import Path

import pandas as pd

from prono.ingest.nhl_models import BoxScore, GameInfo, GoalEvent, PlayByPlay, RegulationScore, ShotEvent, Situation
from prono.storage.base import (
    GoalieReport,
    LineupReport,
    PlayerEntry,
    ReplayPrediction,
    StoredPrediction,
    StoredScorer,
)


def _situation_code(situation: Situation | None) -> str | None:
    return (
        None
        if situation is None
        else f"{int(situation.away_goalie)}{situation.away_skaters}{situation.home_skaters}{int(situation.home_goalie)}"
    )


def _migrations() -> list[tuple[int, str]]:
    files = sorted(
        (f for f in resources.files("prono.storage.migrations").iterdir() if f.name.endswith(".sql")),
        key=lambda f: f.name,
    )
    return [(int(f.name.split("_")[0]), f.read_text()) for f in files]


class SqliteHistoryStore:
    def __init__(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        self._db = sqlite3.connect(path)
        self._db.execute("PRAGMA journal_mode=WAL")
        self._db.execute("PRAGMA foreign_keys=ON")
        self._migrate()

    def close(self) -> None:
        self._db.close()

    @property
    def connection(self) -> sqlite3.Connection:
        return self._db

    def _migrate(self) -> None:
        current = self._db.execute("PRAGMA user_version").fetchone()[0]
        for version, sql in _migrations():
            if version > current:
                with self._transaction():
                    self._db.executescript(sql)
                self._db.execute(f"PRAGMA user_version = {version}")

    @contextmanager
    def _transaction(self) -> Iterator[sqlite3.Connection]:
        try:
            yield self._db
            self._db.commit()
        except BaseException:
            self._db.rollback()
            raise

    def _upsert_teams(self, league: str, games: Iterable[GameInfo]) -> None:
        self._db.executemany(
            "INSERT INTO teams (league, id, abbrev, name, logo_url) VALUES (?, ?, ?, ?, ?) "
            "ON CONFLICT (league, id) DO UPDATE SET abbrev=excluded.abbrev, name=excluded.name, "
            "logo_url=excluded.logo_url",
            [(league, t.id, t.abbrev, t.name, t.logo_url) for g in games for t in (g.home, g.away)],
        )

    def save_schedule(self, league: str, games: Iterable[GameInfo]) -> None:
        games = list(games)
        now = datetime.now(UTC).isoformat()
        with self._transaction():
            self._upsert_teams(league, games)
            self._db.executemany(
                "INSERT INTO games (league, id, season, game_type, start_time_utc, home_team_id, away_team_id, "
                "neutral_site, state, ingested_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) "
                "ON CONFLICT (league, id) DO UPDATE SET start_time_utc=excluded.start_time_utc, "
                "neutral_site=excluded.neutral_site, "
                "state=CASE WHEN games.home_goals_60 IS NULL THEN excluded.state ELSE games.state END",
                [
                    (
                        league,
                        g.id,
                        g.season,
                        g.game_type,
                        g.start_time_utc.isoformat(),
                        g.home.id,
                        g.away.id,
                        int(g.neutral_site),
                        g.state,
                        now,
                    )
                    for g in games
                ],
            )

    def save_final_game(
        self,
        league: str,
        game: GameInfo,
        pbp: PlayByPlay,
        box: BoxScore,
        score: RegulationScore,
    ) -> None:
        with self._transaction():
            self._upsert_teams(league, [game])
            self._db.execute(
                "INSERT OR REPLACE INTO games (league, id, season, game_type, start_time_utc, home_team_id, "
                "away_team_id, neutral_site, state, home_goals_60, away_goals_60, home_goals_final, "
                "away_goals_final, last_period_type, home_empty_net_60, away_empty_net_60, "
                "home_extra_attacker_60, away_extra_attacker_60, ingested_at) "
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                (
                    league,
                    game.id,
                    game.season,
                    game.game_type,
                    game.start_time_utc.isoformat(),
                    game.home.id,
                    game.away.id,
                    int(game.neutral_site),
                    game.state,
                    score.home_goals,
                    score.away_goals,
                    game.home_score,
                    game.away_score,
                    game.last_period_type,
                    score.home_empty_net,
                    score.away_empty_net,
                    score.home_extra_attacker,
                    score.away_extra_attacker,
                    datetime.now(UTC).isoformat(),
                ),
            )
            self._db.executemany(
                "INSERT INTO players (league, id, first_name, last_name, position, last_team_id) "
                "VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT (league, id) DO UPDATE SET "
                "first_name=excluded.first_name, last_name=excluded.last_name, position=excluded.position, "
                "last_team_id=excluded.last_team_id",
                [(league, p.id, p.first_name, p.last_name, p.position, p.team_id) for p in pbp.players],
            )
            for table in ("goals", "shots", "player_game_stats", "goalie_game_stats"):
                self._db.execute(f"DELETE FROM {table} WHERE league = ? AND game_id = ?", (league, game.id))
            self._db.executemany(
                "INSERT INTO goals VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [self._goal_row(league, game.id, g) for g in pbp.goals],
            )
            self._db.executemany(
                "INSERT INTO shots VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [self._shot_row(league, game.id, s) for s in pbp.shots],
            )
            self._db.executemany(
                "INSERT INTO player_game_stats VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [
                    (
                        league,
                        game.id,
                        s.player_id,
                        s.team_id,
                        s.position,
                        s.goals,
                        s.assists,
                        s.shots,
                        s.pp_goals,
                        s.toi_seconds,
                        s.shifts,
                    )
                    for s in box.skaters
                ],
            )
            self._db.executemany(
                "INSERT INTO goalie_game_stats VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [
                    (
                        league,
                        game.id,
                        g.player_id,
                        g.team_id,
                        int(g.starter),
                        g.shots_against,
                        g.saves,
                        g.goals_against,
                        g.toi_seconds,
                    )
                    for g in box.goalies
                ],
            )

    @staticmethod
    def _goal_row(league: str, game_id: int, g: GoalEvent) -> tuple:
        return (
            league,
            game_id,
            g.event_id,
            g.period,
            g.period_type,
            g.seconds_in_period,
            g.team_id,
            int(g.side.value == "home"),
            g.scorer_id,
            g.assist1_id,
            g.assist2_id,
            g.shot_type,
            _situation_code(g.situation),
            g.strength.value,
            int(g.empty_net),
            int(g.extra_attacker),
        )

    @staticmethod
    def _shot_row(league: str, game_id: int, s: ShotEvent) -> tuple:
        return (
            league,
            game_id,
            s.event_id,
            s.period,
            s.period_type,
            s.seconds_in_period,
            s.kind.value,
            s.team_id,
            int(s.side.value == "home"),
            s.shooter_id,
            s.goalie_id,
            s.x,
            s.y,
            s.zone,
            s.shot_type,
            _situation_code(s.situation),
            s.strength.value,
            int(s.empty_net),
            int(s.extra_attacker),
        )

    def final_game_ids(self, league: str) -> set[int]:
        rows = self._db.execute(
            "SELECT id FROM games WHERE league = ? AND home_goals_60 IS NOT NULL", (league,)
        ).fetchall()
        return {row[0] for row in rows}

    def regulation_scores(self, league: str, game_ids: Iterable[int]) -> dict[int, tuple[int, int]]:
        ids = list(game_ids)
        placeholders = ",".join("?" * len(ids))
        rows = self._db.execute(
            f"SELECT id, home_goals_60, away_goals_60 FROM games WHERE league = ? AND id IN ({placeholders})",
            (league, *ids),
        ).fetchall()
        return {row[0]: (row[1], row[2]) for row in rows}

    def games_frame(self, league: str) -> pd.DataFrame:
        frame = pd.read_sql_query(
            "SELECT id, season, game_type, start_time_utc, home_team_id, away_team_id, neutral_site, state, "
            "home_goals_60, away_goals_60, home_goals_final, away_goals_final, last_period_type, "
            "home_empty_net_60, away_empty_net_60, home_extra_attacker_60, away_extra_attacker_60 "
            "FROM games WHERE league = ? ORDER BY start_time_utc, id",
            self._db,
            params=(league,),
        )
        frame["start_time_utc"] = pd.to_datetime(frame["start_time_utc"], utc=True, format="ISO8601")
        return frame

    def goalie_games_frame(self, league: str) -> pd.DataFrame:
        return pd.read_sql_query(
            "SELECT game_id, player_id, team_id, starter, shots_against, saves, goals_against, toi_seconds "
            "FROM goalie_game_stats WHERE league = ?",
            self._db,
            params=(league,),
        )

    def shots_frame(self, league: str) -> pd.DataFrame:
        return pd.read_sql_query(
            "SELECT game_id, event_id, period, period_type, seconds_in_period, kind, team_id, is_home, shooter_id, "
            "goalie_id, x, y, zone, shot_type, situation_code, strength, empty_net, extra_attacker "
            "FROM shots WHERE league = ? ORDER BY game_id, period, seconds_in_period, event_id",
            self._db,
            params=(league,),
        )

    def player_games_frame(self, league: str) -> pd.DataFrame:
        return pd.read_sql_query(
            "SELECT s.game_id, s.player_id, s.team_id, s.position, s.goals, s.toi_seconds, "
            "p.first_name || ' ' || p.last_name AS name FROM player_game_stats s "
            "LEFT JOIN players p ON p.league = s.league AND p.id = s.player_id WHERE s.league = ?",
            self._db,
            params=(league,),
        )

    def goals_frame(self, league: str) -> pd.DataFrame:
        return pd.read_sql_query(
            "SELECT game_id, scorer_id, team_id, period_type, empty_net FROM goals WHERE league = ?",
            self._db,
            params=(league,),
        )

    def save_predictions(self, league: str, rows: Iterable[StoredPrediction]) -> None:
        with self._transaction():
            self._db.executemany(
                "INSERT OR IGNORE INTO predictions VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [
                    (
                        league,
                        r.game_id,
                        r.model_version,
                        r.computed_at,
                        r.start_time_utc,
                        r.p1,
                        r.pn,
                        r.p2,
                        r.pick,
                        r.double_chance,
                        r.confidence,
                        r.payload,
                    )
                    for r in rows
                ],
            )

    _OFFICIAL = (
        "SELECT p.game_id, p.model_version, p.computed_at, p.start_time_utc, p.p1, p.pn, p.p2, p.pick, "
        "p.double_chance, p.confidence, p.payload FROM predictions p "
        "WHERE p.league = ? AND p.computed_at = (SELECT MAX(q.computed_at) FROM predictions q "
        "WHERE q.league = p.league AND q.game_id = p.game_id AND q.computed_at <= q.start_time_utc)"
    )

    @staticmethod
    def _prediction(row: tuple) -> StoredPrediction:
        keys = StoredPrediction.model_fields.keys()
        return StoredPrediction(**dict(zip(keys, row, strict=True)))

    def official_predictions(self, league: str, game_ids: Iterable[int]) -> dict[int, StoredPrediction]:
        ids = set(game_ids)
        return {p.game_id: p for p in self.all_official_predictions(league) if p.game_id in ids}

    def all_official_predictions(self, league: str) -> list[StoredPrediction]:
        return [self._prediction(row) for row in self._db.execute(self._OFFICIAL, (league,)).fetchall()]

    def player_names(self, league: str, ids: Iterable[int]) -> dict[int, str]:
        wanted = [int(i) for i in ids]
        if not wanted:
            return {}
        placeholders = ",".join("?" * len(wanted))
        rows = self._db.execute(
            f"SELECT id, first_name, last_name FROM players WHERE league = ? AND id IN ({placeholders})",
            (league, *wanted),
        ).fetchall()
        return {row[0]: f"{row[1]} {row[2]}".strip() for row in rows}

    def teams(self, league: str) -> dict[int, tuple[str, str, str | None]]:
        rows = self._db.execute("SELECT id, abbrev, name, logo_url FROM teams WHERE league = ?", (league,))
        return {row[0]: (row[1], row[2], row[3]) for row in rows.fetchall()}

    def save_scorers(self, league: str, rows: Iterable[StoredScorer]) -> None:
        with self._transaction():
            self._db.executemany(
                "INSERT OR IGNORE INTO scorer_predictions VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                [
                    (
                        league,
                        r.game_id,
                        r.player_id,
                        r.computed_at,
                        r.start_time_utc,
                        r.model_version,
                        r.team_id,
                        r.probability,
                    )
                    for r in rows
                ],
            )

    def official_scorers(self, league: str, game_ids: Iterable[int]) -> dict[int, list[StoredScorer]]:
        ids = sorted({int(i) for i in game_ids})
        if not ids:
            return {}
        placeholders = ",".join("?" * len(ids))
        rows = self._db.execute(
            "SELECT s.game_id, s.player_id, s.computed_at, s.start_time_utc, s.model_version, s.team_id, s.probability "
            "FROM scorer_predictions s WHERE s.league = ? AND s.game_id IN (" + placeholders + ") "
            "AND s.computed_at = (SELECT MAX(q.computed_at) FROM scorer_predictions q WHERE q.league = s.league "
            "AND q.game_id = s.game_id AND q.computed_at <= q.start_time_utc) ORDER BY s.probability DESC",
            (league, *ids),
        ).fetchall()
        keys = StoredScorer.model_fields.keys()
        out: dict[int, list[StoredScorer]] = {}
        for row in rows:
            scorer = StoredScorer(**dict(zip(keys, row, strict=True)))
            out.setdefault(scorer.game_id, []).append(scorer)
        return out

    def save_replay(self, league: str, rows: Iterable[ReplayPrediction]) -> None:
        with self._transaction():
            self._db.executemany(
                "INSERT OR REPLACE INTO replay_predictions VALUES (?, ?, ?, ?, ?, ?, ?)",
                [(league, r.game_id, r.model_version, r.p1, r.pn, r.p2, int(r.models_disagree)) for r in rows],
            )

    def replay_predictions(self, league: str, model_version: str) -> list[ReplayPrediction]:
        rows = self._db.execute(
            "SELECT game_id, model_version, p1, pn, p2, models_disagree FROM replay_predictions "
            "WHERE league = ? AND model_version = ?",
            (league, model_version),
        ).fetchall()
        keys = ReplayPrediction.model_fields.keys()
        return [ReplayPrediction(**dict(zip(keys, row, strict=True))) for row in rows]

    def player_directory(self, league: str) -> list[PlayerEntry]:
        rows = self._db.execute(
            "SELECT id, first_name, last_name, position, last_team_id FROM players WHERE league = ?", (league,)
        ).fetchall()
        keys = PlayerEntry.model_fields.keys()
        return [PlayerEntry(**dict(zip(keys, row, strict=True))) for row in rows]

    def save_goalie_reports(self, league: str, rows: Iterable[GoalieReport]) -> None:
        with self._transaction():
            self._db.executemany(
                "INSERT OR IGNORE INTO goalie_reports VALUES (?, ?, ?, ?, ?, ?, ?)",
                [(league, r.game_id, r.team_id, r.fetched_at, r.goalie_id, r.goalie_name, r.status) for r in rows],
            )

    def latest_goalie_reports(
        self, league: str, game_ids: Iterable[int], before: str
    ) -> dict[tuple[int, int], GoalieReport]:
        ids = sorted({int(i) for i in game_ids})
        if not ids:
            return {}
        placeholders = ",".join("?" * len(ids))
        rows = self._db.execute(
            "SELECT game_id, team_id, fetched_at, goalie_id, goalie_name, status FROM goalie_reports r "
            "WHERE league = ? AND fetched_at <= ? AND game_id IN (" + placeholders + ") "
            "AND fetched_at = (SELECT MAX(q.fetched_at) FROM goalie_reports q WHERE q.league = r.league "
            "AND q.game_id = r.game_id AND q.team_id = r.team_id AND q.fetched_at <= ?)",
            (league, before, *ids, before),
        ).fetchall()
        keys = GoalieReport.model_fields.keys()
        reports = [GoalieReport(**dict(zip(keys, row, strict=True))) for row in rows]
        return {(r.game_id, r.team_id): r for r in reports}

    def save_lineup_reports(self, league: str, rows: Iterable[LineupReport]) -> None:
        with self._transaction():
            self._db.executemany(
                "INSERT OR IGNORE INTO lineup_reports VALUES (?, ?, ?, ?, ?, ?, ?)",
                [
                    (
                        league,
                        r.team_id,
                        r.fetched_at,
                        r.source_updated_at,
                        json.dumps(r.dressed),
                        json.dumps(r.injured),
                        json.dumps(r.unmatched),
                    )
                    for r in rows
                ],
            )

    def latest_lineups(self, league: str, before: str) -> dict[int, LineupReport]:
        rows = self._db.execute(
            "SELECT team_id, fetched_at, source_updated_at, dressed, injured, unmatched FROM lineup_reports r "
            "WHERE league = ? AND fetched_at = (SELECT MAX(q.fetched_at) FROM lineup_reports q "
            "WHERE q.league = r.league AND q.team_id = r.team_id AND q.fetched_at <= ?)",
            (league, before),
        ).fetchall()
        return {
            row[0]: LineupReport(
                team_id=row[0],
                fetched_at=row[1],
                source_updated_at=row[2],
                dressed=json.loads(row[3]),
                injured=json.loads(row[4]),
                unmatched=json.loads(row[5]),
            )
            for row in rows
        }
