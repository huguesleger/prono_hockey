import pytest

from prono.features.situation import opponent_net_empty, own_goalie_pulled, parse_situation, strength
from prono.ingest.nhl_models import Side, Strength


@pytest.mark.parametrize(
    ("code", "side", "expected"),
    [
        ("1551", Side.HOME, Strength.EV),
        ("1541", Side.HOME, Strength.SH),
        ("1541", Side.AWAY, Strength.PP),
        ("0651", Side.AWAY, Strength.EV),
        ("1560", Side.AWAY, Strength.EV),
        ("0641", Side.AWAY, Strength.PP),
        ("1331", Side.HOME, Strength.EV),
    ],
)
def test_strength(code: str, side: Side, expected: Strength) -> None:
    assert strength(parse_situation(code), side) is expected


def test_empty_net_and_extra_attacker() -> None:
    home_pulled = parse_situation("1560")
    assert opponent_net_empty(home_pulled, Side.AWAY)
    assert own_goalie_pulled(home_pulled, Side.HOME)
    assert not opponent_net_empty(home_pulled, Side.HOME)


@pytest.mark.parametrize("code", [None, "", "15", "abcd"])
def test_invalid_situation(code: str | None) -> None:
    assert parse_situation(code) is None
    assert strength(parse_situation(code), Side.HOME) is Strength.EV
