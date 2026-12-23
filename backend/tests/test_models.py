import numpy as np
import pandas as pd
import pytest

from prono.backtest.metrics import calibration_error, log_loss, summary
from prono.models.calibration import fit_calibrator
from prono.models.elo import EloParams, elo_pregame, fit_ordered_logit
from prono.models.frame import AWAY, DRAW, HOME, GoalieSettings, goalie_quality, outcome
from prono.models.poisson import (
    PoissonParams,
    best_score_by_outcome,
    fit_poisson,
    most_likely_score,
    outcome_probabilities,
    predict_lambdas,
    score_matrix,
)


def _league(n_days: int = 300, seed: int = 0) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    teams = np.arange(1, 9)
    attack = np.linspace(-0.3, 0.3, 8)
    rows = []
    for day in range(n_days):
        home, away = rng.choice(teams, 2, replace=False)
        lam_h = np.exp(1.0 + 0.1 + attack[home - 1] - 0.0)
        lam_a = np.exp(1.0 + attack[away - 1])
        hg, ag = rng.poisson(lam_h), rng.poisson(lam_a)
        rows.append(
            {
                "id": day,
                "season": 20232024,
                "day": pd.Timestamp("2023-10-01") + pd.Timedelta(days=day),
                "home_team_id": home,
                "away_team_id": away,
                "neutral_site": 0,
                "home_goals_nen": hg,
                "away_goals_nen": ag,
                "home_goals_60": hg,
                "away_goals_60": ag,
                "home_xg": lam_h,
                "away_xg": lam_a,
                "home_gdq": 0.0,
                "away_gdq": 0.0,
                "home_rest": 2,
                "away_rest": 2,
            }
        )
    frame = pd.DataFrame(rows)
    frame["outcome"] = outcome(frame["home_goals_60"], frame["away_goals_60"])
    return frame


def test_poisson_recovers_team_order_and_home_ice() -> None:
    frame = _league(1500)
    fit = fit_poisson(frame, frame["day"].max(), 20232024, PoissonParams(half_life_days=10_000, ridge=1.0))
    attacks = [fit.attack(t) for t in range(1, 9)]
    assert np.all(np.diff(attacks) > -0.08)
    assert attacks[-1] - attacks[0] > 0.4
    assert 0.0 < fit.home < 0.25


def test_score_matrix_and_outcomes_are_probabilities() -> None:
    m = score_matrix(3.1, 2.8, -0.05)
    assert m.sum() == pytest.approx(1.0)
    p = outcome_probabilities(np.array([3.1, 2.0]), np.array([2.8, 3.5]), 0.0)
    assert p.sum(axis=1) == pytest.approx([1.0, 1.0])
    assert p[0, HOME] > p[0, AWAY]
    assert p[1, AWAY] > p[1, HOME]
    assert 0.15 < p[0, DRAW] < 0.3
    assert most_likely_score(3.1, 2.8, 0.0)[2] < 0.12


def test_best_score_by_outcome_stays_inside_each_outcome() -> None:
    matrix = score_matrix(3.24, 2.38, 0.1, 0.45)
    (hh, ha, hp), (dh, da, dp), (ah, aa, ap) = best_score_by_outcome(matrix)
    assert hh > ha and dh == da and ah < aa
    assert matrix[np.tril_indices_from(matrix, -1)].max() == pytest.approx(hp)
    assert np.diag(matrix).max() == pytest.approx(dp)
    assert matrix[np.triu_indices_from(matrix, 1)].max() == pytest.approx(ap)
    assert (dh, da) == (2, 2)
    assert (hh, ha) == (3, 2)


def test_predict_unknown_team_falls_back_to_average() -> None:
    frame = _league(200)
    fit = fit_poisson(frame, frame["day"].max(), 20232024, PoissonParams())
    new = frame.head(1).assign(home_team_id=99)
    lam_h, _ = predict_lambdas(fit, new)
    assert np.isfinite(lam_h).all()


def test_elo_never_uses_future_results() -> None:
    frame = _league(300)
    base = elo_pregame(frame, EloParams())
    changed = frame.copy()
    changed.loc[250:, ["home_goals_60", "away_goals_60"]] = [9, 0]
    changed["outcome"] = outcome(changed["home_goals_60"], changed["away_goals_60"])
    after = elo_pregame(changed, EloParams())
    assert np.allclose(base.iloc[:251], after.iloc[:251])


def test_ordered_logit_is_monotonic() -> None:
    frame = _league(1500)
    diffs = elo_pregame(frame, EloParams()).to_numpy()
    model = fit_ordered_logit(diffs, frame["outcome"].to_numpy())
    p = model.predict(np.array([-200.0, 0.0, 200.0]))
    assert np.all(np.diff(p[:, HOME]) > 0)
    assert np.all(np.diff(p[:, AWAY]) < 0)
    assert p.sum(axis=1) == pytest.approx([1, 1, 1])


def test_goalie_quality_only_uses_past_games() -> None:
    frame = pd.DataFrame(
        {
            "id": [1, 2, 3],
            "day": pd.to_datetime(["2024-01-01", "2024-01-03", "2024-01-05"]),
            "home_team_id": [1, 1, 1],
            "away_team_id": [2, 2, 2],
            "home_starter": [10.0, 10.0, 10.0],
            "away_starter": [20.0, 20.0, 20.0],
        }
    )
    per_game = pd.DataFrame(
        {
            "game_id": [1, 2, 3],
            "player_id": [10, 10, 10],
            "xga": [3.0, 3.0, 0.0],
            "ga": [0.0, 0.0, 9.0],
            "shots": [30] * 3,
        }
    )
    quality = goalie_quality(frame, per_game, GoalieSettings())
    assert quality.loc[1, "home_gq"] == 0.0
    assert quality.loc[3, "home_gq"] > quality.loc[2, "home_gq"] > 0


def test_calibrator_fixes_underestimated_draws() -> None:
    rng = np.random.default_rng(1)
    p = np.tile([0.45, 0.15, 0.40], (5000, 1))
    y = rng.choice([HOME, DRAW, AWAY], size=5000, p=[0.40, 0.25, 0.35])
    calibrated = fit_calibrator(p, y).apply(p)
    assert calibrated[:, DRAW].mean() == pytest.approx(0.25, abs=0.02)
    assert log_loss(calibrated, y) < log_loss(p, y)


def test_metrics() -> None:
    p = np.array([[0.6, 0.2, 0.2], [0.2, 0.3, 0.5]])
    y = np.array([HOME, AWAY])
    result = summary(p, y)
    assert result["reussite_1n2"] == 1.0
    assert result["reussite_double_chance"] == 1.0
    assert calibration_error(p, y)[0] >= 0
