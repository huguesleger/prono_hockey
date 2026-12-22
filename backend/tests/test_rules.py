from prono.decision.rules import Confidence, decide


def test_clear_favorite_is_high() -> None:
    d = decide(0.55, 0.22, 0.23, models_disagree=False)
    assert (d.pick, d.confidence, d.double_chance_safe) == ("1", Confidence.HIGH, True)
    assert d.double_chance == "1N"


def test_slight_favorite_gets_double_chance() -> None:
    d = decide(0.33, 0.22, 0.45, models_disagree=False)
    assert (d.pick, d.confidence, d.double_chance) == ("2", Confidence.MEDIUM, "N2")


def test_close_game_is_low_and_never_picks_draw_alone() -> None:
    d = decide(0.37, 0.27, 0.36, models_disagree=False)
    assert d.close_game
    assert d.confidence is Confidence.LOW
    assert d.pick in {"1", "2"}


def test_disagreement_lowers_confidence() -> None:
    assert decide(0.55, 0.22, 0.23, models_disagree=True).confidence is Confidence.MEDIUM
    assert decide(0.37, 0.27, 0.36, models_disagree=True).confidence is Confidence.LOW
