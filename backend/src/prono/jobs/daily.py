import argparse
import logging
from collections.abc import Callable
from datetime import UTC, datetime, timedelta
from zoneinfo import ZoneInfo

import pandas as pd

from prono.backtest.scorers import has_scorer_params, load_scorer_params
from prono.backtest.walk_forward import LEAGUES, LeagueConfig
from prono.config import DATA_DIR, DEL, HISTORY_DB, MAGNUS, NHL, RAW_CACHE_DIR
from prono.ingest.del_client import DelClient
from prono.ingest.del_ingest import ingest_del
from prono.ingest.dfo_client import DfoClient, DfoError
from prono.ingest.dfo_ingest import refresh_announcements
from prono.ingest.dfo_parse import DfoFormatError
from prono.ingest.magnus_client import MagnusClient
from prono.ingest.magnus_ingest import ingest_magnus
from prono.ingest.nhl_client import NhlClient
from prono.ingest.nhl_ingest import ingest_recent
from prono.ingest.raw_cache import RawCache
from prono.jobs.load_history import current_season
from prono.models.params_store import load_params
from prono.predict.scorers import UpcomingSide, predict_scorers
from prono.predict.service import is_limited, predict_upcoming, stored
from prono.publish.builder import game_card, parse_prediction, scorer_cards, scorer_rate, team_ref
from prono.publish.performance import live_entries, performance, replay_entries
from prono.publish.schema import GameCard, LeaguePerformance, PerformanceFile, Scorer, UpcomingFile
from prono.publish.writer import write_json
from prono.storage.sqlite_store import SqliteHistoryStore

log = logging.getLogger(__name__)

PARIS = ZoneInfo("Europe/Paris")
PUBLIC_DIR = DATA_DIR / "public"
MODEL_VERSION = "v1"


def display_window(now: datetime) -> tuple[datetime, datetime]:
    today = now.astimezone(PARIS).replace(hour=0, minute=0, second=0, microsecond=0)
    return today.astimezone(UTC), (today + timedelta(days=2)).astimezone(UTC)


def season_start(season: int) -> datetime:
    return datetime(season // 10000, 9, 1, tzinfo=UTC)


def refresh_data(store: SqliteHistoryStore, now: datetime) -> None:
    nhl = NhlClient(RawCache(RAW_CACHE_DIR / "nhl"))
    magnus = MagnusClient(RawCache(RAW_CACHE_DIR / "magnus"))
    german = DelClient(RawCache(RAW_CACHE_DIR))
    try:
        for name, report in (
            (NHL, ingest_recent(nhl, store, now.date())),
            (MAGNUS, ingest_magnus(magnus, store, [current_season(now.date())])),
            (DEL, ingest_del(german, store, [current_season(now.date())])),
        ):
            log.info("%s : %s matchs au calendrier, %s nouveaux résultats", name, report.scheduled, report.stored)
            for anomaly in report.anomalies:
                log.warning("%s anomalie %s", name, anomaly)
    finally:
        nhl.close()
        magnus.close()
        german.close()
    refresh_nhl_announcements(store, now)


def refresh_nhl_announcements(store: SqliteHistoryStore, now: datetime) -> None:
    client = DfoClient()
    try:
        report = refresh_announcements(client, store, now)
        log.info(
            "NHL annonces : %s gardiens (%s confirmés), %s alignements, %s noms non reconnus",
            report.goalies,
            report.confirmed,
            report.lineups,
            len(report.unmatched),
        )
    except (DfoError, DfoFormatError) as error:
        log.warning("NHL annonces indisponibles, gardien prévu par la rotation : %s", error)
    finally:
        client.close()


def save_fresh_scorers(
    store: SqliteHistoryStore, league: LeagueConfig, games: pd.DataFrame, fresh: list, now: datetime
) -> None:
    sides = [
        UpcomingSide(
            game_id=gid,
            team_id=int(games.at[gid, team_column]),
            start=games.at[gid, "start_time_utc"],
            season=int(games.at[gid, "season"]),
            is_home=is_home,
            lam_team=lam,
        )
        for gid, p in fresh
        for team_column, is_home, lam in (
            ("home_team_id", 1, p.expected_goals.home),
            ("away_team_id", 0, p.expected_goals.away),
        )
    ]
    computed_at = fresh[0][1].computed_at if fresh else now
    rows = predict_scorers(
        store,
        league.code,
        set(league.train_seasons),
        load_scorer_params(MODEL_VERSION, league.code),
        sides,
        f"{league.code.lower()}-scorers-{MODEL_VERSION}",
        computed_at,
        store.latest_lineups(league.code, computed_at.isoformat()),
    )
    store.save_scorers(league.code, rows)
    log.info("%s : %s buteurs calculés", league.code, len(rows))


def scorer_lookup(store: SqliteHistoryStore, league: str, game_ids: list[int]) -> Callable[[int], list[Scorer]]:
    official = store.official_scorers(league, game_ids)
    stats = store.player_games_frame(league)
    names = dict(zip(stats["player_id"], stats["name"], strict=False))
    names.update(store.player_names(league, {s.player_id for rows in official.values() for s in rows}))
    played = stats[stats["game_id"].isin(official)]
    goals = {gid: dict(zip(g["player_id"], g["goals"], strict=True)) for gid, g in played.groupby("game_id")}
    return lambda gid: scorer_cards(official.get(gid, []), names, goals.get(gid))


def league_cards(
    store: SqliteHistoryStore, league: LeagueConfig, now: datetime
) -> tuple[list[GameCard], LeaguePerformance]:
    params = load_params(league.code, MODEL_VERSION)
    fresh = predict_upcoming(store, league, params, f"{league.code.lower()}-{MODEL_VERSION}", now)
    games = store.games_frame(league.code).set_index("id", drop=False)
    store.save_predictions(league.code, [stored(gid, games.at[gid, "start_time_utc"], p) for gid, p in fresh])
    fresh_by_id = dict(fresh)
    if has_scorer_params(MODEL_VERSION, league.code):
        save_fresh_scorers(store, league, games, fresh, now)
    teams = store.teams(league.code)
    start, end = display_window(now)
    shown = games[(games["start_time_utc"] >= pd.Timestamp(start)) & (games["start_time_utc"] < pd.Timestamp(end))]
    official = store.official_predictions(league.code, shown["id"])
    limited = is_limited(league.code)
    history_preds = {p.game_id: p for p in store.all_official_predictions(league.code)}
    finished_games = games[games["id"].isin(history_preds) & games["home_goals_60"].notna()]
    scorers = scorer_lookup(store, league.code, [*shown["id"], *finished_games["id"]])
    upcoming = [
        game_card(
            league.code,
            game,
            teams,
            fresh_by_id.get(int(game["id"])) or parse_prediction(official.get(int(game["id"]))),
            now,
            limited,
            scorers(int(game["id"])),
        )
        for _, game in shown.iterrows()
    ]
    finished = [
        game_card(
            league.code,
            game,
            teams,
            parse_prediction(history_preds[int(game["id"])]),
            now,
            limited,
            scorers(int(game["id"])),
        )
        for _, game in finished_games.iterrows()
    ]
    log.info("%s : %s prédictions calculées, %s matchs affichés", league.code, len(fresh), len(upcoming))
    team = {tid: team_ref(teams, tid) for tid in teams}
    live = live_entries(finished)
    replays = replay_entries(
        store.replay_predictions(league.code, f"{league.code.lower()}-{MODEL_VERSION}"),
        games,
        team,
        {e.id for e in live},
    )
    perf = performance(
        league.code,
        [*live, *replays],
        scorer_rate(finished),
        now,
        season_start(current_season(now.date())),
    )
    return upcoming, perf


def main() -> None:
    parser = argparse.ArgumentParser(description="Job quotidien : résultats, pronostics, publication des JSON")
    parser.add_argument("--skip-refresh", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    logging.getLogger("httpx").setLevel(logging.WARNING)
    now = datetime.now(UTC).replace(microsecond=0)
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        if not args.skip_refresh:
            refresh_data(store, now)
        results = {code: league_cards(store, league, now) for code, league in LEAGUES.items()}
    finally:
        store.close()
    games = sorted((c for upcoming, _ in results.values() for c in upcoming), key=lambda c: c.start_time_utc)
    write_json(PUBLIC_DIR, "upcoming.json", UpcomingFile(generated_at=now, games=games))
    write_json(
        PUBLIC_DIR,
        "performance.json",
        PerformanceFile(
            generated_at=now,
            leagues=[perf for _, perf in results.values()],
        ),
    )
    log.info("publié dans %s : %s matchs", PUBLIC_DIR, len(games))


if __name__ == "__main__":
    main()
