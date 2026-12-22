from dataclasses import dataclass, field
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import pandas as pd

from prono.config import NHL
from prono.ingest.dfo_client import DfoClient
from prono.ingest.dfo_parse import AnnouncedGame, AnnouncedGoalie, ProjectedLineup
from prono.models.names import NameResolver
from prono.storage.base import GoalieReport, HistoryStore, LineupReport

EASTERN = ZoneInfo("America/New_York")
MATCH_WINDOW = pd.Timedelta(hours=6)
DAYS_AHEAD = 2


@dataclass
class AnnouncementReport:
    goalies: int = 0
    confirmed: int = 0
    lineups: int = 0
    unmatched: list[str] = field(default_factory=list)


def match_game(games: pd.DataFrame, announced: AnnouncedGame, team_ids: dict[str, int]) -> int | None:
    home = team_ids.get(announced.home_abbrev)
    away = team_ids.get(announced.away_abbrev)
    if home is None or away is None:
        return None
    start = pd.Timestamp(announced.start_time_utc)
    candidates = games[
        (games["home_team_id"] == home)
        & (games["away_team_id"] == away)
        & ((games["start_time_utc"] - start).abs() <= MATCH_WINDOW)
    ]
    return int(candidates["id"].iloc[0]) if len(candidates) == 1 else None


def goalie_report(
    game_id: int, team_id: int, goalie: AnnouncedGoalie, resolver: NameResolver, fetched_at: str
) -> GoalieReport:
    return GoalieReport(
        game_id=game_id,
        team_id=team_id,
        fetched_at=fetched_at,
        goalie_id=resolver.resolve(goalie.name, team_id, goalie=True),
        goalie_name=goalie.name,
        status=goalie.status,
    )


def lineup_report(team_id: int, lineup: ProjectedLineup, resolver: NameResolver, fetched_at: str) -> LineupReport:
    skaters = {name: resolver.resolve(name, team_id, goalie=False) for name in lineup.skaters}
    out = {name: resolver.resolve(name, team_id) for name in lineup.out}
    return LineupReport(
        team_id=team_id,
        fetched_at=fetched_at,
        source_updated_at=lineup.updated_at,
        dressed=[pid for pid in skaters.values() if pid is not None],
        injured=[pid for pid in out.values() if pid is not None],
        unmatched=[name for name, pid in (skaters | out).items() if pid is None],
    )


def refresh_announcements(client: DfoClient, store: HistoryStore, now: datetime) -> AnnouncementReport:
    fetched_at = now.isoformat()
    games = store.games_frame(NHL)
    games = games[games["home_goals_60"].isna()]
    team_ids = {abbrev: tid for tid, (abbrev, _, _) in store.teams(NHL).items()}
    resolver = NameResolver(store.player_directory(NHL))
    today = now.astimezone(EASTERN).date()
    report = AnnouncementReport()
    goalies: list[GoalieReport] = []
    slugs: dict[int, str] = {}
    for offset in range(DAYS_AHEAD):
        for announced in client.starting_goalies(today + timedelta(days=offset)):
            game_id = match_game(games, announced, team_ids)
            if game_id is None:
                report.unmatched.append(f"{announced.away_abbrev}@{announced.home_abbrev}")
                continue
            for abbrev, slug, goalie in (
                (announced.home_abbrev, announced.home_slug, announced.home),
                (announced.away_abbrev, announced.away_slug, announced.away),
            ):
                slugs[team_ids[abbrev]] = slug
                if goalie is not None:
                    goalies.append(goalie_report(game_id, team_ids[abbrev], goalie, resolver, fetched_at))
    store.save_goalie_reports(NHL, goalies)
    report.goalies = len(goalies)
    report.confirmed = sum(g.status == "Confirmed" for g in goalies)
    report.unmatched += [g.goalie_name for g in goalies if g.goalie_id is None]
    lineups = [lineup_report(team_id, client.lineup(slug), resolver, fetched_at) for team_id, slug in slugs.items()]
    store.save_lineup_reports(NHL, lineups)
    report.lineups = len(lineups)
    report.unmatched += [name for lineup in lineups for name in lineup.unmatched]
    return report
