import logging
from collections.abc import Callable

from prono.config import DEL
from prono.features.regulation_score import RegulationScoreMismatch, check_consistency, regulation_score
from prono.ingest.del_client import DelApiError, DelClient
from prono.ingest.del_parse import PLAYOFFS, REGULAR_SEASON, DelParseError, parse_detail, parse_schedule
from prono.ingest.nhl_ingest import IngestReport
from prono.storage.base import HistoryStore

log = logging.getLogger(__name__)


def bucket_year(season: int) -> int:
    return season // 10000


def ingest_del(
    client: DelClient,
    store: HistoryStore,
    seasons: list[int],
    progress: Callable[[str], None] = log.info,
) -> IngestReport:
    report = IngestReport()
    existing = store.final_game_ids(DEL)
    for season in sorted(seasons):
        year = bucket_year(season)
        games = [
            g
            for league_id in (REGULAR_SEASON, PLAYOFFS)
            for g in parse_schedule(client.schedule(year, league_id), year)
        ]
        store.save_schedule(DEL, games)
        report.scheduled += len(games)
        todo = [g for g in games if g.is_final and g.id not in existing]
        report.skipped_existing += sum(1 for g in games if g.id in existing)
        progress(f"DEL {season}: {len(games)} matchs, {len(todo)} à charger")
        for index, game in enumerate(todo, start=1):
            try:
                pbp, box = parse_detail(client.events(game.id), client.roster(game.id), client.goalies(game.id), game)
                score = check_consistency(
                    regulation_score(pbp.goals),
                    pbp.goals,
                    game.last_period_type,
                    game.home_score or 0,
                    game.away_score or 0,
                )
            except (DelApiError, DelParseError, RegulationScoreMismatch, KeyError, ValueError, TypeError) as error:
                report.anomalies.append(
                    f"{game.id} {game.away.abbrev}@{game.home.abbrev} {game.start_time_utc.date()}: {error}"
                )
                continue
            store.save_final_game(DEL, game, pbp, box, score)
            report.stored += 1
            if index % 100 == 0:
                progress(f"DEL {season}: {index}/{len(todo)}")
    return report
