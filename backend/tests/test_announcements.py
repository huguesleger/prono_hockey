import json
from datetime import UTC, datetime, timedelta

import numpy as np
import pandas as pd

from prono.ingest.dfo_ingest import lineup_report, match_game
from prono.ingest.dfo_parse import page_props, projected_lineup, starting_goalies
from prono.models.frame import announce_starters
from prono.models.names import NameResolver, normalize
from prono.predict.scorers import probable_lineup
from prono.predict.service import confirmed_starters, trusted_starters
from prono.storage.base import GoalieReport, LineupReport, PlayerEntry
from prono.storage.sqlite_store import SqliteHistoryStore

NOW = datetime(2026, 12, 22, 18, tzinfo=UTC)
START = NOW + timedelta(hours=6)


def _html(props: dict) -> str:
    payload = json.dumps({"props": {"pageProps": props}})
    return f'<html><script id="__NEXT_DATA__" type="application/json">{payload}</script></html>'


def _goalie_row(home_status: str | None) -> dict:
    return {
        "dateGmt": "2026-12-23T00:00:00.000Z",
        "homeTeamAbbreviation": "TBL",
        "awayTeamAbbreviation": "STL",
        "homeTeamSlug": "tampa-bay-lightning",
        "awayTeamSlug": "st-louis-blues",
        "homeGoalieName": "Andrei Vasilevskiy",
        "homeNewsStrengthName": home_status,
        "awayGoalieName": None,
    }


PLAYERS = [
    PlayerEntry(id=1, first_name="Andrei", last_name="Vasilevskiy", position="G", last_team_id=14),
    PlayerEntry(id=2, first_name="Zachary", last_name="Bolduc", position="C", last_team_id=8),
    PlayerEntry(id=3, first_name="Samuel", last_name="Bolduc", position="D", last_team_id=2),
    PlayerEntry(id=4, first_name="Tim", last_name="Stützle", position="C", last_team_id=9),
    PlayerEntry(id=5, first_name="Brandon", last_name="Hagel", position="L", last_team_id=14),
]


def test_goalies_page_is_parsed_with_status() -> None:
    games = starting_goalies(page_props(_html({"data": [_goalie_row("Confirmed"), _goalie_row(None)]})))
    assert games[0].start_time_utc == datetime(2026, 12, 23, tzinfo=UTC)
    assert games[0].home.name == "Andrei Vasilevskiy"
    assert games[0].home.status == "Confirmed"
    assert games[0].away is None
    assert games[1].home.status == "Unconfirmed"


def test_lineup_page_separates_dressed_and_out() -> None:
    players = [
        {"name": "Brandon Hagel", "categoryIdentifier": "oi", "groupIdentifier": "ir"},
        {"name": "Zack Bolduc", "categoryIdentifier": "ev", "groupIdentifier": "f1"},
        {"name": "Zack Bolduc", "categoryIdentifier": "pp", "groupIdentifier": "pp1"},
        {"name": "Andrei Vasilevskiy", "categoryIdentifier": "ev", "groupIdentifier": "g"},
    ]
    lineup = projected_lineup(
        page_props(_html({"combinations": {"teamAbbreviation": "TBL", "updatedAt": "x", "players": players}}))
    )
    assert lineup.skaters == ["Zack Bolduc"]
    assert lineup.goalies == ["Andrei Vasilevskiy"]
    assert lineup.out == ["Brandon Hagel"]


def test_names_resolve_accents_nicknames_and_homonyms() -> None:
    resolver = NameResolver(PLAYERS)
    assert normalize("Tim Stützle") == "tim stutzle"
    assert resolver.resolve("Tim Stutzle", 9) == 4
    assert resolver.resolve("Zack Bolduc", 8) == 2
    assert resolver.resolve("Zack Bolduc", 30) is None
    assert resolver.resolve("Andrei Vasilevskiy", 14, goalie=False) is None
    report = lineup_report(
        14,
        projected_lineup(
            page_props(
                _html(
                    {
                        "combinations": {
                            "teamAbbreviation": "TBL",
                            "players": [
                                {"name": "Brandon Hagel", "categoryIdentifier": "oi", "groupIdentifier": "ir"},
                                {"name": "Inconnu Total", "categoryIdentifier": "ev", "groupIdentifier": "f2"},
                            ],
                        }
                    }
                )
            )
        ),
        resolver,
        NOW.isoformat(),
    )
    assert report.injured == [5]
    assert report.unmatched == ["Inconnu Total"]


def test_announced_game_is_matched_by_teams_and_time() -> None:
    games = pd.DataFrame(
        {
            "id": [10, 11],
            "home_team_id": [14, 14],
            "away_team_id": [19, 19],
            "start_time_utc": [pd.Timestamp(START), pd.Timestamp(START + timedelta(days=3))],
        }
    )
    announced = starting_goalies(page_props(_html({"data": [_goalie_row("Confirmed")]})))[0]
    assert match_game(games, announced, {"TBL": 14, "STL": 19}) == 10
    assert match_game(games, announced, {"TBL": 14}) is None


def test_only_trusted_announcements_replace_the_rotation_and_only_for_upcoming_games() -> None:
    reports = {
        (10, 14): GoalieReport(
            game_id=10, team_id=14, fetched_at="t", goalie_id=1, goalie_name="A", status="Confirmed"
        ),
        (10, 19): GoalieReport(game_id=10, team_id=19, fetched_at="t", goalie_id=7, goalie_name="B", status="Likely"),
        (11, 14): GoalieReport(
            game_id=11, team_id=14, fetched_at="t", goalie_id=8, goalie_name="C", status="Unconfirmed"
        ),
        (9, 14): GoalieReport(game_id=9, team_id=14, fetched_at="t", goalie_id=9, goalie_name="D", status="Confirmed"),
    }
    assert trusted_starters(reports) == {(10, 14): 1, (10, 19): 7, (9, 14): 9}
    assert confirmed_starters(reports) == {(10, 14), (9, 14)}
    frame = pd.DataFrame(
        {
            "id": [9, 10, 11],
            "home_team_id": [14, 14, 14],
            "away_team_id": [19, 19, 19],
            "home_starter": [3.0, np.nan, np.nan],
            "away_starter": [4.0, np.nan, np.nan],
            "is_upcoming": [0, 1, 1],
        }
    )
    filled = announce_starters(frame, trusted_starters(reports))
    assert filled["home_starter"].tolist()[:2] == [3.0, 1.0]
    assert np.isnan(filled["home_starter"].iloc[2])
    assert filled["away_starter"].tolist()[:2] == [4.0, 7.0]


def test_an_announcement_made_after_the_prediction_time_is_ignored(tmp_path) -> None:
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    early = GoalieReport(
        game_id=10, team_id=14, fetched_at=NOW.isoformat(), goalie_id=1, goalie_name="A", status="Likely"
    )
    late = early.model_copy(
        update={"fetched_at": (NOW + timedelta(hours=2)).isoformat(), "goalie_id": 2, "status": "Confirmed"}
    )
    store.save_goalie_reports("NHL", [early, late])
    assert store.latest_goalie_reports("NHL", [10], (NOW + timedelta(hours=1)).isoformat())[(10, 14)].goalie_id == 1
    assert (
        store.latest_goalie_reports("NHL", [10], (NOW + timedelta(hours=3)).isoformat())[(10, 14)].status == "Confirmed"
    )
    assert store.latest_goalie_reports("NHL", [10], (NOW - timedelta(hours=1)).isoformat()) == {}
    lineup = LineupReport(
        team_id=14, fetched_at=NOW.isoformat(), source_updated_at=None, dressed=[1], injured=[2], unmatched=[]
    )
    store.save_lineup_reports("NHL", [lineup])
    assert store.latest_lineups("NHL", (NOW + timedelta(hours=1)).isoformat())[14] == lineup
    assert store.latest_lineups("NHL", (NOW - timedelta(hours=1)).isoformat()) == {}


def test_lineup_uses_the_projection_or_removes_injured_players() -> None:
    last = pd.Timestamp(NOW - timedelta(days=1))
    played = pd.DataFrame(
        {
            "player_id": [*range(100, 114), 200],
            "team_id": [14] * 14 + [3],
            "start_time_utc": [last] * 14 + [pd.Timestamp(NOW - timedelta(days=5))],
        }
    )
    injured = LineupReport(
        team_id=14, fetched_at="t", source_updated_at=None, dressed=[], injured=[100, 101], unmatched=[]
    )
    assert sorted(probable_lineup(played, 14, pd.Timestamp(START), injured)["player_id"]) == list(range(102, 114))
    projected = injured.model_copy(update={"dressed": [*range(102, 113), 200]})
    lineup = probable_lineup(played, 14, pd.Timestamp(START), projected)
    assert sorted(lineup["player_id"]) == [*range(102, 113), 200]
    assert probable_lineup(played, 14, pd.Timestamp(last), projected)["player_id"].tolist() == [200]
