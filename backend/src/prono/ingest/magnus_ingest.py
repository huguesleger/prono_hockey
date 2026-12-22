import logging
from collections.abc import Callable

from prono.config import MAGNUS
from prono.features.regulation_score import RegulationScoreMismatch, check_consistency, regulation_score
from prono.ingest.magnus_client import MagnusApiError, MagnusClient
from prono.ingest.magnus_parse import MagnusParseError, magnus_season, parse_detail, parse_listing
from prono.ingest.nhl_ingest import IngestReport
from prono.storage.base import HistoryStore

log = logging.getLogger(__name__)


def ingest_magnus(
    client: MagnusClient,
    store: HistoryStore,
    seasons: list[int],
    progress: Callable[[str], None] = log.info,
) -> IngestReport:
    report = IngestReport()
    existing = store.final_game_ids(MAGNUS)
    competitions = [c for c in client.competitions() if magnus_season(c["saison"]) in seasons]
    for competition in sorted(competitions, key=lambda c: c["saison"]):
        season = magnus_season(competition["saison"])
        listing = [
            item for phase in client.phases(competition["id"]) for item in parse_listing(client.games(phase["id"]))
        ]
        store.save_schedule(MAGNUS, [game for game, _ in listing])
        report.scheduled += len(listing)
        todo = [(g, teams) for g, teams in listing if g.is_final and g.id not in existing]
        report.skipped_existing += sum(1 for g, _ in listing if g.id in existing)
        progress(f"Magnus {season}: {len(listing)} matchs, {len(todo)} à charger")
        for index, (game, teams) in enumerate(todo, start=1):
            try:
                pbp, box = parse_detail(client.detail(game.id, finished=True), game, teams)
                score = check_consistency(
                    regulation_score(pbp.goals),
                    pbp.goals,
                    game.last_period_type,
                    game.home_score or 0,
                    game.away_score or 0,
                )
            except (MagnusApiError, MagnusParseError, RegulationScoreMismatch, KeyError, ValueError) as error:
                report.anomalies.append(
                    f"{game.id} {game.away.abbrev}@{game.home.abbrev} {game.start_time_utc.date()}: {error}"
                )
                continue
            store.save_final_game(MAGNUS, game, pbp, box, score)
            report.stored += 1
            if index % 50 == 0:
                progress(f"Magnus {season}: {index}/{len(todo)}")
    return report
