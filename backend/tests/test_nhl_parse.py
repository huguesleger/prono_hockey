from prono.ingest.nhl_models import ShotKind, Side
from prono.ingest.nhl_parse import clock_to_seconds, parse_boxscore, parse_play_by_play, parse_schedule


def test_schedule_keeps_neutral_site_and_outcome(load_fixture) -> None:
    games = parse_schedule(load_fixture("nhl/schedule_week.json"))
    global_series = next(g for g in games if g.id == 2026020577)
    assert global_series.neutral_site
    assert global_series.is_final
    assert (global_series.home.abbrev, global_series.away.abbrev) == ("CHI", "OTT")
    assert global_series.last_period_type == "REG"
    assert any(not g.is_final for g in games)


def test_shots_are_attributed_to_the_shooting_team(load_fixture) -> None:
    raw = load_fixture("nhl/pbp_ot.json")
    pbp = parse_play_by_play(raw)
    team_of = {p.id: p.team_id for p in pbp.players}
    blocked = [s for s in pbp.shots if s.kind is ShotKind.BLOCKED]
    assert blocked
    assert all(team_of[s.shooter_id] == s.team_id for s in pbp.shots if s.shooter_id in team_of)
    assert all((s.side is Side.HOME) == (s.team_id == pbp.home_team_id) for s in pbp.shots)
    assert len([s for s in pbp.shots if s.kind is ShotKind.GOAL]) == len(pbp.goals)


def test_boxscore_lines(load_fixture) -> None:
    box = parse_boxscore(load_fixture("nhl/box_ot.json"))
    starters = [g for g in box.goalies if g.starter]
    assert len(starters) == 2
    assert {g.team_id for g in starters} == {2, 3}
    assert all(s.toi_seconds > 0 for s in box.skaters)
    assert sum(s.goals for s in box.skaters) == 7


def test_clock_to_seconds() -> None:
    assert clock_to_seconds("17:39") == 1059
    assert clock_to_seconds(None) == 0
