from dataclasses import dataclass

import numpy as np
import pandas as pd
from scipy import sparse
from scipy.optimize import minimize
from scipy.stats import poisson

MAX_GOALS = 10
SHOTS_PER_GAME = 30.0
COVARIATES = ("own_b2b", "opp_b2b", "own_rested", "opp_rested")
GOALIE = "opp_gdq"


@dataclass(frozen=True)
class PoissonParams:
    half_life_days: float = 60.0
    season_carry: float = 0.7
    ridge: float = 5.0
    xg_weight: float = 0.6
    rho: float = 0.0
    draw_inflation: float = 0.0
    window_days: int = 900


@dataclass(frozen=True)
class PoissonFit:
    teams: dict[int, int]
    theta: np.ndarray
    goalie_beta: float = 0.0

    @property
    def mu(self) -> float:
        return float(self.theta[0])

    @property
    def home(self) -> float:
        return float(self.theta[1])

    def attack(self, team: int) -> float:
        return float(self.theta[2 + self.teams[team]]) if team in self.teams else 0.0

    def defense(self, team: int) -> float:
        n = len(self.teams)
        return float(self.theta[2 + n + self.teams[team]]) if team in self.teams else 0.0

    @property
    def betas(self) -> np.ndarray:
        return self.theta[2 + 2 * len(self.teams) :]


def _long(frame: pd.DataFrame) -> pd.DataFrame:
    def side(own: str, opp: str, is_home: int) -> pd.DataFrame:
        return pd.DataFrame(
            {
                "team": frame[f"{own}_team_id"].to_numpy(),
                "opp": frame[f"{opp}_team_id"].to_numpy(),
                "home": is_home * (1 - frame["neutral_site"].to_numpy()),
                "goals": frame.get(f"{own}_goals_nen", pd.Series(np.nan, index=frame.index)).to_numpy(),
                "xg": frame.get(f"{own}_xg", pd.Series(np.nan, index=frame.index)).to_numpy(),
                "opp_gdq": SHOTS_PER_GAME * frame[f"{opp}_gdq"].to_numpy(),
                "own_b2b": (frame[f"{own}_rest"] <= 1).astype(float).to_numpy(),
                "opp_b2b": (frame[f"{opp}_rest"] <= 1).astype(float).to_numpy(),
                "own_rested": (frame[f"{own}_rest"] >= 3).astype(float).to_numpy(),
                "opp_rested": (frame[f"{opp}_rest"] >= 3).astype(float).to_numpy(),
                "day": frame["day"].to_numpy(),
                "season": frame["season"].to_numpy(),
            }
        )

    return pd.concat([side("home", "away", 1), side("away", "home", 0)], ignore_index=True)


def _design(long: pd.DataFrame, teams: dict[int, int]) -> sparse.csr_matrix:
    n = len(teams)
    rows = np.arange(len(long))
    known_t = long["team"].map(teams)
    known_o = long["opp"].map(teams)
    blocks = [
        sparse.csr_matrix(np.column_stack([np.ones(len(long)), long["home"].to_numpy()])),
        sparse.csr_matrix(
            (np.ones(known_t.notna().sum()), (rows[known_t.notna()], known_t.dropna().astype(int))),
            shape=(len(long), n),
        ),
        sparse.csr_matrix(
            (-np.ones(known_o.notna().sum()), (rows[known_o.notna()], known_o.dropna().astype(int))),
            shape=(len(long), n),
        ),
        sparse.csr_matrix(long[list(COVARIATES)].to_numpy(dtype=float)),
    ]
    return sparse.hstack(blocks, format="csr")


def fit_poisson(
    train: pd.DataFrame,
    as_of: pd.Timestamp,
    current_season: int,
    params: PoissonParams,
    warm: PoissonFit | None = None,
) -> PoissonFit:
    recent = train[train["day"] >= as_of - pd.Timedelta(days=params.window_days)]
    long = _long(recent)
    teams = {t: i for i, t in enumerate(sorted(set(long["team"]) | set(long["opp"])))}
    n = len(teams)
    x = _design(long, teams)
    y = ((1 - params.xg_weight) * long["goals"] + params.xg_weight * long["xg"]).to_numpy()
    age = (as_of - pd.to_datetime(long["day"])).dt.days.to_numpy()
    w = np.exp(-np.log(2) / params.half_life_days * age) * np.where(
        long["season"].to_numpy() == current_season, 1.0, params.season_carry
    )
    penalty = np.zeros(x.shape[1])
    penalty[2 : 2 + 2 * n] = params.ridge
    penalty[2 + 2 * n :] = 0.01

    def objective(theta: np.ndarray) -> tuple[float, np.ndarray]:
        eta = x @ theta
        lam = np.exp(eta)
        loss = -np.sum(w * (y * eta - lam)) + 0.5 * np.sum(penalty * theta**2)
        grad = -(x.T @ (w * (y - lam))) + penalty * theta
        return loss, grad

    start = np.zeros(x.shape[1])
    start[0] = np.log(max(np.average(y, weights=w), 0.1))
    if warm is not None:
        start[0:2] = warm.theta[0:2]
        start[2 + 2 * n :] = warm.betas
        for team, i in teams.items():
            start[2 + i] = warm.attack(team)
            start[2 + n + i] = warm.defense(team)
    result = minimize(objective, start, jac=True, method="L-BFGS-B")
    return PoissonFit(teams=teams, theta=result.x, goalie_beta=_goalie_beta(long, x @ result.x, w))


def _goalie_beta(long: pd.DataFrame, eta: np.ndarray, w: np.ndarray) -> float:
    goals = long["goals"].to_numpy()
    g = long[GOALIE].to_numpy()

    def objective(beta: np.ndarray) -> tuple[float, np.ndarray]:
        lam = np.exp(eta + beta[0] * g)
        return -np.sum(w * (goals * beta[0] * g - lam)), np.array([-np.sum(w * g * (goals - lam))])

    return float(minimize(objective, np.zeros(1), jac=True, method="L-BFGS-B").x[0])


def predict_lambdas(fit: PoissonFit, games: pd.DataFrame) -> tuple[np.ndarray, np.ndarray]:
    long = _long(games)
    eta = _design(long, fit.teams) @ fit.theta + fit.goalie_beta * long[GOALIE].to_numpy()
    lam = np.exp(eta)
    n = len(games)
    return lam[:n], lam[n:]


def score_matrix(lam_home: float, lam_away: float, rho: float, draw_inflation: float = 0.0) -> np.ndarray:
    goals = np.arange(MAX_GOALS + 1)
    matrix = np.outer(poisson.pmf(goals, lam_home), poisson.pmf(goals, lam_away))
    matrix[0, 0] *= max(1 - lam_home * lam_away * rho, 0.0)
    matrix[0, 1] *= max(1 + lam_home * rho, 0.0)
    matrix[1, 0] *= max(1 + lam_away * rho, 0.0)
    matrix[1, 1] *= max(1 - rho, 0.0)
    matrix[np.diag_indices_from(matrix)] *= 1 + draw_inflation
    return matrix / matrix.sum()


def outcome_probabilities(
    lam_home: np.ndarray, lam_away: np.ndarray, rho: float, draw_inflation: float = 0.0
) -> np.ndarray:
    def one(h: float, a: float) -> list[float]:
        m = score_matrix(h, a, rho, draw_inflation)
        return [np.tril(m, -1).sum(), np.trace(m), np.triu(m, 1).sum()]

    return np.array([one(h, a) for h, a in zip(lam_home, lam_away, strict=True)])


def best_score_by_outcome(matrix: np.ndarray) -> list[tuple[int, int, float]]:
    rows, cols = np.indices(matrix.shape)
    masks = (rows > cols, rows == cols, rows < cols)
    best = [np.unravel_index(np.argmax(np.where(mask, matrix, -1.0)), matrix.shape) for mask in masks]
    return [(int(h), int(a), float(matrix[h, a])) for h, a in best]


def most_likely_score(
    lam_home: float, lam_away: float, rho: float, draw_inflation: float = 0.0
) -> tuple[int, int, float]:
    m = score_matrix(lam_home, lam_away, rho, draw_inflation)
    h, a = np.unravel_index(np.argmax(m), m.shape)
    return int(h), int(a), float(m[h, a])
