from datetime import UTC, datetime, timedelta

import numpy as np
import pandas as pd

from prono.models.scorers import (
    ScorerParams,
    ScorerPriors,
    decayed_prior_sums,
    scorer_features,
    scorer_probability,
)
from prono.predict.scorers import probable_lineup
from prono.publish.builder import scorer_cards
from prono.storage.base import StoredScorer
from prono.storage.sqlite_store import SqliteHistoryStore

PRIORS = ScorerPriors(rate={"F": 0.014, "D": 0.004}, toi={"F": 15.0, "D": 19.0}, team_goals=2.9)


def _frame(goals: list[float], toi: float = 18.0) -> pd.DataFrame:
    days = pd.date_range("2026-10-01", periods=len(goals), freq="2D")
    return pd.DataFrame(
        {
            "game_id": range(1, len(goals) + 1),
            "player_id": 7,
            "team_id": 1,
            "group": "F",
            "day": days,
            "season": 20262027,
            "goals_nen": goals,
            "ixg": [0.3] * len(goals),
            "toi": [toi] * len(goals),
            "is_upcoming": [0] * len(goals),
        }
    )


def _teams(n: int) -> pd.DataFrame:
    return pd.DataFrame({"team_id": 1, "day": pd.date_range("2026-10-01", periods=n, freq="2D"), "goals": 3.0})


def test_prior_sums_only_use_earlier_games() -> None:
    sums = decayed_prior_sums(
        np.array([1, 1, 1, 2]), np.array([0.0, 2.0, 4.0, 4.0]), np.array([[1.0], [2.0], [4.0], [8.0]]), 1e9
    )
    assert np.allclose(sums[:, 0], [0.0, 1.0, 3.0, 0.0])


def test_a_game_never_counts_in_its_own_prediction() -> None:
    quiet = scorer_features(_frame([0, 0, 0, 0]), _teams(4), PRIORS, ScorerParams())
    hat_trick = scorer_features(_frame([0, 0, 0, 3]), _teams(4), PRIORS, ScorerParams())
    assert quiet["rate"].iloc[-1] == hat_trick["rate"].iloc[-1]
    assert quiet["team_baseline"].iloc[-1] == hat_trick["team_baseline"].iloc[-1]
    assert hat_trick["toi_pred"].iloc[0] == PRIORS.toi["F"]
    assert hat_trick["toi_pred"].iloc[-1] == 18.0


def test_rate_moves_from_position_prior_toward_the_player() -> None:
    features = scorer_features(_frame([1, 1, 1, 1, 0]), _teams(5), PRIORS, ScorerParams(goal_weight=1.0))
    assert features["rate"].iloc[0] == PRIORS.rate["F"]
    assert features["rate"].iloc[-1] > features["rate"].iloc[1] > PRIORS.rate["F"]


def test_probability_grows_with_team_expected_goals() -> None:
    features = scorer_features(_frame([0, 1, 0, 1]), _teams(4), PRIORS, ScorerParams())
    low = scorer_probability(features, np.full(len(features), 2.0), ScorerParams())
    high = scorer_probability(features, np.full(len(features), 4.0), ScorerParams())
    assert np.all(high > low)
    assert np.all((low > 0) & (low < 1))


def test_lineup_is_the_last_game_before_kick_off() -> None:
    start = pd.Timestamp("2026-12-20T00:00Z")
    played = pd.DataFrame(
        {
            "team_id": [1, 1, 1, 1, 2],
            "player_id": [10, 11, 10, 12, 20],
            "start_time_utc": [start, start, start + timedelta(days=2), start + timedelta(days=2), start],
        }
    )
    lineup = probable_lineup(played, 1, start + timedelta(days=3))
    assert sorted(lineup["player_id"]) == [10, 12]
    assert probable_lineup(played, 1, start).empty


def _stored(player: int, p: float, computed: datetime, start: datetime) -> StoredScorer:
    return StoredScorer(
        game_id=5,
        player_id=player,
        computed_at=computed.isoformat(),
        start_time_utc=start.isoformat(),
        model_version="nhl-scorers-v1",
        team_id=1,
        probability=p,
    )


def test_official_scorers_and_cards(tmp_path) -> None:
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    now = datetime(2026, 12, 21, 12, tzinfo=UTC)
    start = now + timedelta(hours=10)
    store.save_scorers("NHL", [_stored(i, 0.1 * i, now, start) for i in range(1, 8)])
    store.save_scorers("NHL", [_stored(1, 0.9, start + timedelta(minutes=1), start)])
    official = store.official_scorers("NHL", [5])[5]
    assert [s.player_id for s in official][:2] == [7, 6]
    cards = scorer_cards(official, {7: "Sept"}, {7: 1, 6: 0})
    assert [c.player_id for c in cards] == [7, 6, 5, 4, 3]
    assert cards[0].name == "Sept"
    assert cards[0].scored is True
    assert cards[1].scored is False
    assert all(c.scored is None for c in scorer_cards(official, {}, None))


def test_per_game_frame_counts_goals_per_game_without_xg() -> None:
    from prono.models.scorers import player_game_frame

    games = pd.DataFrame(
        {
            "id": [1, 2],
            "season": 20262027,
            "start_time_utc": pd.to_datetime(["2026-10-01 18:30", "2026-10-03 18:30"], utc=True),
            "home_team_id": 1,
            "home_goals_60": [3.0, np.nan],
        }
    )
    stats = pd.DataFrame(
        {
            "game_id": [1, 2],
            "player_id": 7,
            "team_id": 1,
            "position": "A",
            "goals": [2, 0],
            "toi_seconds": 0,
            "name": "X",
        }
    )
    goals = pd.DataFrame(
        {"game_id": [1, 1], "scorer_id": [7.0, 7.0], "empty_net": [0, 1], "period_type": ["REG", "OT"]}
    )
    frame = player_game_frame(stats, games, pd.DataFrame(), goals, None, per_game=True)
    assert frame["game_id"].tolist() == [1]
    row = frame.iloc[0]
    assert (row["toi"], row["ixg"], row["goals_nen"], row["goals_reg"], row["group"]) == (1.0, 0.0, 1, 1, "F")


def test_per_game_rate_ignores_the_game_being_predicted() -> None:
    params = ScorerParams(half_life_days=1e9, goal_weight=1.0, prior_minutes=10.0, per_game=True)
    priors = ScorerPriors(rate={"F": 0.2, "D": 0.08}, toi={"F": 1.0, "D": 1.0}, team_goals=2.9)
    quiet = scorer_features(_frame([0, 0, 0, 0], toi=1.0), _teams(4), priors, params)
    brace = scorer_features(_frame([1, 1, 1, 2], toi=1.0), _teams(4), priors, params)
    assert quiet["toi_pred"].iloc[-1] == 1.0
    assert np.isclose(brace["rate"].iloc[-1], (3 + 10 * 0.2) / (3 + 10))
    assert brace["rate"].iloc[-1] > quiet["rate"].iloc[-1]
