from datetime import UTC, datetime

from prono.features.regulation_score import check_consistency, regulation_score
from prono.ingest.del_parse import del_season, parse_detail, parse_schedule
from prono.ingest.nhl_models import Strength


def _match(mid: int, status: str = "AFTER_MATCH", start: str = "2026-12-20 19:30:00", **results) -> dict:
    return {
        "id": mid,
        "start_date": start,
        "league_id": 1,
        "status": status,
        "home": {"id": 11, "name": "Kölner Haie", "shortcut": "KEC"},
        "guest": {"id": 15, "name": "Schwenninger Wild Wings", "shortcut": "SWW"},
        "results": {
            "extra_time": results.get("extra_time", False),
            "shooting": results.get("shooting", False),
            "contumacy": status == "CONTUMACY",
            "score": {"final": {"score_home": results.get("home", 0), "score_guest": results.get("away", 0)}},
        },
    }


def _goal(gid: int, time: int, team: str, balance: str = "EQ", en: bool = False, shooting: bool = False) -> dict:
    return {
        "time": time,
        "type": "goal",
        "data": {
            "id": gid,
            "team": team,
            "balance": balance,
            "en": en,
            "ea": False,
            "shooting": shooting,
            "scorer": {"playerId": 7 if team == "home" else 8},
            "assistants": [{"playerId": 9}],
        },
    }


def _keeper(team: str, player: int) -> dict:
    return {"time": 0, "type": "goalkeeperChange", "data": {"team": team, "player": {"playerId": player}}}


ROSTER = {
    "home": {
        "101": {"playerId": 1, "name": "A", "surname": "Home", "position": "GK"},
        "211": {"playerId": 7, "name": "B", "surname": "Shooter", "position": "FO"},
    },
    "visitor": {
        "101": {"playerId": 2, "name": "C", "surname": "Away", "position": "GK"},
        "211": {"playerId": 8, "name": "D", "surname": "Winger", "position": "DE"},
    },
}
GOALIES = [
    {"playerId": 1, "teamId": 11, "saves": 30, "goalsAgainst": 3, "timeOnIce": 3900},
    {"playerId": 2, "teamId": 15, "saves": 25, "goalsAgainst": 3, "timeOnIce": 3900},
    {"playerId": 3, "teamId": 15, "saves": 0, "goalsAgainst": 0, "timeOnIce": 0},
]


def test_schedule_skips_forfeits_and_unscheduled_games_and_converts_berlin_time() -> None:
    raw = {
        "matches": [
            _match(1),
            _match(2, "CONTUMACY"),
            _match(3, "BEFORE_MATCH", "0000-00-00 00:00:00"),
            _match(4, "BEFORE_MATCH"),
        ]
    }
    games = parse_schedule(raw, 2026)
    assert [g.id for g in games] == [1, 4]
    assert games[0].start_time_utc == datetime(2026, 12, 20, 18, 30, tzinfo=UTC)
    assert games[0].season == del_season(2026) == 20262027
    assert games[0].is_final and not games[1].is_final
    assert games[1].home_score is None


def test_shootout_goal_is_not_a_regulation_or_overtime_goal() -> None:
    game = parse_schedule({"matches": [_match(1, home=4, away=3, extra_time=True, shooting=True)]}, 2026)[0]
    events = {
        "1": [_keeper("home", 1), _keeper("visitor", 2), _goal(10, 300, "home", "PP1")],
        "2": [_goal(11, 1500, "visitor"), _goal(12, 1700, "home", "SH1")],
        "3": [_goal(13, 3500, "home"), _goal(16, 3550, "visitor"), _goal(14, 3590, "visitor", en=True)],
        "overtime": [],
        "shootout": [_goal(15, 3900, "home", "GWS", shooting=True)],
    }
    pbp, box = parse_detail(events, ROSTER, GOALIES, game)
    assert game.last_period_type == "SO"
    assert [g.event_id for g in pbp.goals] == [10, 11, 12, 13, 16, 14]
    assert [g.strength for g in pbp.goals][:3] == [Strength.PP, Strength.EV, Strength.SH]
    assert pbp.goals[1].period == 2 and pbp.goals[1].seconds_in_period == 300
    score = check_consistency(regulation_score(pbp.goals), pbp.goals, game.last_period_type, 4, 3)
    assert (score.home_goals, score.away_goals, score.away_empty_net) == (3, 3, 1)
    assert {(g.player_id, g.starter, g.shots_against) for g in box.goalies} == {(1, True, 33), (2, True, 28)}
    assert {p.id: p.position for p in pbp.players} == {1: "G", 7: "F", 2: "G", 8: "D"}


def test_penalty_shot_during_the_game_counts() -> None:
    game = parse_schedule({"matches": [_match(1, home=2, away=1)]}, 2026)[0]
    events = {
        "1": [_goal(10, 100, "home")],
        "2": [_goal(11, 1500, "home", "PS", shooting=True)],
        "3": [_goal(12, 3000, "visitor")],
    }
    pbp, _ = parse_detail(events, ROSTER, GOALIES, game)
    score = check_consistency(regulation_score(pbp.goals), pbp.goals, "REG", 2, 1)
    assert (score.home_goals, score.away_goals) == (2, 1)


def test_overtime_goal_counts_as_period_four() -> None:
    game = parse_schedule({"matches": [_match(1, home=2, away=1, extra_time=True)]}, 2026)[0]
    events = {
        "1": [_goal(10, 100, "home")],
        "2": [],
        "3": [_goal(11, 3000, "visitor")],
        "overtime": [_goal(12, 3700, "home")],
    }
    pbp, _ = parse_detail(events, ROSTER, GOALIES, game)
    assert game.last_period_type == "OT"
    assert (pbp.goals[-1].period, pbp.goals[-1].period_type, pbp.goals[-1].seconds_in_period) == (4, "OT", 100)
    score = check_consistency(regulation_score(pbp.goals), pbp.goals, "OT", 2, 1)
    assert (score.home_goals, score.away_goals) == (1, 1)
