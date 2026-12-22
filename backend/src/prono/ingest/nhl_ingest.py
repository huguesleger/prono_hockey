import logging
from collections.abc import Callable, Iterator
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from datetime import date, timedelta

from prono.config import NHL, NHL_GAME_TYPES
from prono.features.regulation_score import RegulationScoreMismatch, check_consistency, regulation_score
from prono.ingest.nhl_client import NhlApiError, NhlClient
from prono.ingest.nhl_models import GameInfo
from prono.ingest.nhl_parse import parse_boxscore, parse_play_by_play, parse_schedule
from prono.storage.base import HistoryStore

log = logging.getLogger(__name__)


@dataclass
class IngestReport:
    scheduled: int = 0
    stored: int = 0
    skipped_existing: int = 0
    anomalies: list[str] = field(default_factory=list)


def season_start_year(season: int) -> int:
    return season // 10000


def season_games(client: NhlClient, season: int, until: date) -> Iterator[GameInfo]:
    first = client.schedule(date(season_start_year(season), 10, 1))
    start = date.fromisoformat(first.get("regularSeasonStartDate") or f"{season_start_year(season)}-10-01")
    end = min(date.fromisoformat(first.get("playoffEndDate") or until.isoformat()), until)
    current: date | None = start
    seen: set[int] = set()
    while current is not None and current <= end:
        week = client.schedule(current)
        for game in parse_schedule(week):
            if game.season == season and game.game_type in NHL_GAME_TYPES and game.id not in seen:
                seen.add(game.id)
                yield game
        next_start = week.get("nextStartDate")
        current = date.fromisoformat(next_start) if next_start else None


def ingest_seasons(
    client: NhlClient,
    store: HistoryStore,
    seasons: list[int],
    until: date,
    workers: int = 4,
    progress: Callable[[str], None] = log.info,
) -> IngestReport:
    report = IngestReport()
    existing = store.final_game_ids(NHL)
    for season in seasons:
        games = list(season_games(client, season, until))
        store.save_schedule(NHL, games)
        report.scheduled += len(games)
        todo = [g for g in games if g.is_final and g.id not in existing]
        report.skipped_existing += sum(1 for g in games if g.id in existing)
        progress(f"{season}: {len(games)} matchs, {len(todo)} à charger")
        with ThreadPoolExecutor(max_workers=workers) as pool:
            fetched = pool.map(lambda g: (g, _fetch_raw(client, g)), todo)
            for index, (game, raw) in enumerate(fetched, start=1):
                problem = raw if isinstance(raw, str) else _store(store, game, raw)
                report.anomalies += [problem] if problem else []
                report.stored += 0 if problem else 1
                if index % 200 == 0:
                    progress(f"{season}: {index}/{len(todo)}")
    return report


def _fetch_raw(client: NhlClient, game: GameInfo) -> tuple[dict, dict] | str:
    try:
        return client.play_by_play(game.id), client.boxscore(game.id)
    except NhlApiError as error:
        return f"{game.id}: {error}"


def _store(store: HistoryStore, game: GameInfo, raw: tuple[dict, dict]) -> str | None:
    try:
        pbp = parse_play_by_play(raw[0])
        box = parse_boxscore(raw[1])
        score = check_consistency(
            regulation_score(pbp.goals),
            pbp.goals,
            game.last_period_type or pbp.last_period_type,
            game.home_score or 0,
            game.away_score or 0,
        )
    except (RegulationScoreMismatch, KeyError, ValueError) as error:
        return f"{game.id} {game.away.abbrev}@{game.home.abbrev} {game.start_time_utc.date()}: {error}"
    store.save_final_game(NHL, game, pbp, box, score)
    return None


def ingest_recent(client: NhlClient, store: HistoryStore, today: date, days_back: int = 3) -> IngestReport:
    report = IngestReport()
    games = [
        g
        for start in (today - timedelta(days=days_back), today + timedelta(days=4))
        for g in parse_schedule(client.schedule(start))
        if g.game_type in NHL_GAME_TYPES
    ]
    unique = list({g.id: g for g in games}.values())
    store.save_schedule(NHL, unique)
    existing = store.final_game_ids(NHL)
    report.scheduled = len(unique)
    for game in (g for g in unique if g.is_final and g.id not in existing):
        raw = _fetch_raw(client, game)
        problem = raw if isinstance(raw, str) else _store(store, game, raw)
        report.anomalies += [problem] if problem else []
        report.stored += 0 if problem else 1
    return report
