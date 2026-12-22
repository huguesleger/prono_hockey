import pytest

from prono.features.regulation_score import RegulationScoreMismatch, check_consistency, regulation_score
from prono.ingest.nhl_parse import parse_linescore, parse_play_by_play


def test_regulation_win_with_empty_net_goal(load_fixture) -> None:
    pbp = parse_play_by_play(load_fixture("nhl/pbp.json"))
    score = regulation_score(pbp.goals)
    assert (score.home_goals, score.away_goals) == (2, 5)
    assert score.away_empty_net == 1
    assert score.home_empty_net == 0
    assert score.outcome == "2"
    check_consistency(score, pbp.goals, pbp.last_period_type, 2, 5)


def test_overtime_game_is_a_draw_after_60(load_fixture) -> None:
    pbp = parse_play_by_play(load_fixture("nhl/pbp_ot.json"))
    score = regulation_score(pbp.goals)
    assert (score.home_goals, score.away_goals) == (3, 3)
    assert score.outcome == "N"
    assert score.away_extra_attacker == 1
    assert score.home_empty_net == score.away_empty_net == 0
    check_consistency(score, pbp.goals, pbp.last_period_type, 4, 3)


def test_shootout_attempts_are_ignored(load_fixture) -> None:
    pbp = parse_play_by_play(load_fixture("nhl/pbp_so.json"))
    score = regulation_score(pbp.goals)
    assert (score.home_goals, score.away_goals) == (2, 2)
    assert score.home_empty_net == score.away_empty_net == 0
    assert all(g.period_type != "SO" for g in pbp.goals)
    assert all(s.period_type != "SO" for s in pbp.shots)
    check_consistency(score, pbp.goals, pbp.last_period_type, 3, 2)


def test_matches_independent_linescore(load_fixture) -> None:
    pbp = parse_play_by_play(load_fixture("nhl/pbp_ot.json"))
    score = regulation_score(pbp.goals)
    assert parse_linescore(load_fixture("nhl/rightrail_ot.json")) == (score.home_goals, score.away_goals)


def test_inconsistent_final_score_is_rejected(load_fixture) -> None:
    pbp = parse_play_by_play(load_fixture("nhl/pbp.json"))
    with pytest.raises(RegulationScoreMismatch):
        check_consistency(regulation_score(pbp.goals), pbp.goals, "REG", 3, 5)
