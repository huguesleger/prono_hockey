from dataclasses import dataclass

import numpy as np
import pandas as pd
from scipy.optimize import minimize
from scipy.special import expit

from prono.models.frame import AWAY, DRAW, HOME


@dataclass(frozen=True)
class EloParams:
    k: float = 6.0
    home_advantage: float = 35.0
    season_revert: float = 0.3
    margin_weight: float = 0.5


def elo_pregame(frame: pd.DataFrame, params: EloParams) -> pd.Series:
    ratings: dict[int, float] = {}
    seasons: dict[int, int] = {}
    diffs = np.empty(len(frame))

    def rating(team: int, season: int) -> float:
        value = ratings.get(team, 1500.0)
        if seasons.get(team, season) != season:
            value = 1500.0 + (1 - params.season_revert) * (value - 1500.0)
        seasons[team] = season
        return value

    for i, game in enumerate(frame.itertuples()):
        home = rating(game.home_team_id, game.season)
        away = rating(game.away_team_id, game.season)
        diff = home - away + params.home_advantage * (1 - game.neutral_site)
        diffs[i] = diff
        ratings[game.home_team_id], ratings[game.away_team_id] = home, away
        if np.isnan(game.home_goals_60):
            continue
        expected = 1.0 / (1.0 + 10 ** (-diff / 400.0))
        actual = 1.0 if game.outcome == HOME else 0.5 if game.outcome == DRAW else 0.0
        margin = abs(game.home_goals_60 - game.away_goals_60)
        delta = params.k * (1 + params.margin_weight * np.log1p(margin)) * (actual - expected)
        ratings[game.home_team_id] = home + delta
        ratings[game.away_team_id] = away - delta
    return pd.Series(diffs, index=frame.index, name="elo_diff")


@dataclass(frozen=True)
class OrderedLogit:
    slope: float
    cut_low: float
    cut_high: float

    def predict(self, diff: np.ndarray) -> np.ndarray:
        z = self.slope * np.asarray(diff) / 100.0
        p_away = expit(self.cut_low - z)
        p_not_home = expit(self.cut_high - z)
        return np.column_stack([1 - p_not_home, p_not_home - p_away, p_away])


def fit_ordered_logit(diff: np.ndarray, outcome: np.ndarray, weights: np.ndarray | None = None) -> OrderedLogit:
    y = np.asarray(outcome)
    w = np.ones(len(y)) if weights is None else weights

    def loss(theta: np.ndarray) -> float:
        model = OrderedLogit(theta[0], theta[1], theta[1] + np.exp(theta[2]))
        p = model.predict(diff)
        picked = p[np.arange(len(y)), np.select([y == HOME, y == DRAW, y == AWAY], [0, 1, 2])]
        return -np.sum(w * np.log(np.clip(picked, 1e-12, 1)))

    result = minimize(loss, np.array([0.3, -0.6, np.log(1.1)]), method="Nelder-Mead", options={"maxiter": 2000})
    return OrderedLogit(result.x[0], result.x[1], result.x[1] + np.exp(result.x[2]))
