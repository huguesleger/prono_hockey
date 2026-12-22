from prono.features.regulation_score import check_consistency, regulation_score
from prono.ingest.magnus_parse import magnus_season, parse_detail, parse_listing
from prono.ingest.nhl_models import Strength


def _game(load_fixture, game_id: int):
    listing = parse_listing(load_fixture("magnus/rencontres.json"))
    return next((g, teams) for g, teams in listing if g.id == game_id)


def test_listing(load_fixture) -> None:
    listing = parse_listing(load_fixture("magnus/rencontres.json"))
    game, teams = next((g, t) for g, t in listing if g.id == 77745)
    assert game.season == 20262027 == magnus_season(2027)
    assert (game.home.abbrev, game.away.abbrev) == ("GAP", "CHA")
    assert (game.home.id, game.away.id) == (390, 392)
    assert (game.home_score, game.away_score, game.last_period_type) == (2, 1, "REG")
    assert game.is_final
    assert teams[366] == 390
    assert any(not g.is_final for g, _ in listing)


def _score(load_fixture, game_id: int, detail: str):
    game, teams = _game(load_fixture, game_id)
    pbp, box = parse_detail(load_fixture(f"magnus/{detail}.json"), game, teams)
    score = check_consistency(
        regulation_score(pbp.goals), pbp.goals, game.last_period_type, game.home_score, game.away_score
    )
    return game, pbp, box, score


def test_regulation_win(load_fixture) -> None:
    _, pbp, box, score = _score(load_fixture, 77745, "detail_reg")
    assert (score.home_goals, score.away_goals, score.outcome) == (2, 1, "1")
    starters = [g for g in box.goalies if g.starter]
    assert {g.team_id for g in starters} == {390, 392}
    assert sum(g.goals_against for g in box.goalies) == 3
    assert sum(s.goals for s in box.skaters) == 3


def test_overtime_is_a_draw_after_60(load_fixture) -> None:
    _, pbp, _, score = _score(load_fixture, 77744, "detail_ot")
    assert (score.home_goals, score.away_goals, score.outcome) == (3, 3, "N")
    assert [g.period_type for g in pbp.goals].count("OT") == 1
    assert any(g.strength is Strength.PP for g in pbp.goals)


def test_shootout_is_a_draw_after_60(load_fixture) -> None:
    _, _, _, score = _score(load_fixture, 77760, "detail_so")
    assert (score.home_goals, score.away_goals, score.outcome) == (1, 1, "N")
