import logging
from dataclasses import dataclass, field

import numpy as np
import pandas as pd

from prono.config import DEL, HISTORY_DB, MAGNUS, NHL
from prono.models.calibration import IDENTITY, fit_calibrator
from prono.models.elo import EloParams, OrderedLogit, elo_pregame, fit_ordered_logit
from prono.models.frame import build_frame
from prono.models.naive import naive_probabilities
from prono.models.poisson import PoissonFit, PoissonParams, fit_poisson, outcome_probabilities, predict_lambdas
from prono.storage.sqlite_store import SqliteHistoryStore

log = logging.getLogger(__name__)

XG_TRAIN_SEASONS = {20212022}
TUNE_SEASONS = (20222023, 20232024, 20242025)
VALIDATION_SEASON = 20252026
LIVE_SEASON = 20262027


@dataclass(frozen=True)
class LeagueConfig:
    code: str
    label: str
    use_xg: bool
    train_seasons: frozenset[int] = frozenset(XG_TRAIN_SEASONS)
    tune_seasons: tuple[int, ...] = TUNE_SEASONS
    validation_season: int = VALIDATION_SEASON
    live_season: int = LIVE_SEASON


LEAGUES = {
    NHL: LeagueConfig(code=NHL, label="NHL", use_xg=True),
    MAGNUS: LeagueConfig(code=MAGNUS, label="Ligue Magnus", use_xg=False),
    DEL: LeagueConfig(code=DEL, label="DEL", use_xg=False),
}
OUTCOME_COLUMNS = ("p1", "pn", "p2")


@dataclass(frozen=True)
class ModelParams:
    poisson: PoissonParams = field(default_factory=PoissonParams)
    elo: EloParams = field(default_factory=EloParams)
    ensemble_weight: float = 0.7
    calibrate: bool = False
    elo_window_days: int = 1100
    naive_window_days: int = 730


def load_frame(league: LeagueConfig = LEAGUES[NHL]) -> pd.DataFrame:
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        return build_frame(
            store.games_frame(league.code),
            store.goalie_games_frame(league.code),
            store.shots_frame(league.code),
            set(league.train_seasons),
            use_xg=league.use_xg,
        )
    finally:
        store.close()


def _columns(prefix: str, p: np.ndarray) -> dict[str, np.ndarray]:
    return {f"{prefix}_{name}": p[:, i] for i, name in enumerate(OUTCOME_COLUMNS)}


def walk_forward(frame: pd.DataFrame, seasons: tuple[int, ...], params: ModelParams) -> pd.DataFrame:
    frame = frame.assign(elo_diff=elo_pregame(frame, params.elo))
    days = sorted(frame.loc[frame["season"].isin(seasons), "day"].unique())
    fit: PoissonFit | None = None
    logit: OrderedLogit | None = None
    rows = []
    for index, day in enumerate(days):
        day = pd.Timestamp(day)
        today = frame[frame["day"] == day]
        train = frame[frame["day"] < day]
        season = int(today["season"].iloc[0])
        fit = fit_poisson(train, day, season, params.poisson, warm=fit)
        lam_home, lam_away = predict_lambdas(fit, today)
        if logit is None or index % 7 == 0:
            recent = train[train["day"] >= day - pd.Timedelta(days=params.elo_window_days)]
            logit = fit_ordered_logit(recent["elo_diff"].to_numpy(), recent["outcome"].to_numpy())
        naive = naive_probabilities(train[train["day"] >= day - pd.Timedelta(days=params.naive_window_days)])
        rows.append(
            pd.DataFrame(
                {
                    "id": today["id"].to_numpy(),
                    "season": season,
                    "day": day,
                    "game_type": today["game_type"].to_numpy(),
                    "home_team_id": today["home_team_id"].to_numpy(),
                    "away_team_id": today["away_team_id"].to_numpy(),
                    "outcome": today["outcome"].to_numpy(),
                    "lam_home": lam_home,
                    "lam_away": lam_away,
                    "elo_diff": today["elo_diff"].to_numpy(),
                    **_columns("naive", np.tile(naive, (len(today), 1))),
                    **_columns(
                        "poisson",
                        outcome_probabilities(lam_home, lam_away, params.poisson.rho, params.poisson.draw_inflation),
                    ),
                    **_columns("elo", logit.predict(today["elo_diff"].to_numpy())),
                }
            )
        )
        if index % 50 == 0:
            log.info("%s : %s/%s journées", day.date(), index + 1, len(days))
    return pd.concat(rows, ignore_index=True)


def probabilities(predictions: pd.DataFrame, prefix: str) -> np.ndarray:
    return predictions[[f"{prefix}_{c}" for c in OUTCOME_COLUMNS]].to_numpy()


def assemble(predictions: pd.DataFrame, weight: float, calibrate: bool = False) -> pd.DataFrame:
    blended = weight * probabilities(predictions, "poisson") + (1 - weight) * probabilities(predictions, "elo")
    out = predictions.assign(**_columns("raw", blended))
    calibrated = np.empty_like(blended)
    for season in sorted(out["season"].unique()):
        mask = (out["season"] == season).to_numpy()
        past = (out["season"] < season).to_numpy()
        calibrator = fit_calibrator(blended[past], out.loc[past, "outcome"].to_numpy()) if past.any() else IDENTITY
        calibrated[mask] = calibrator.apply(blended[mask]) if calibrate else blended[mask]
    poisson = probabilities(out, "poisson")
    elo = probabilities(out, "elo")
    favorite = np.where(blended[:, 0] >= blended[:, 2], 0, 2)
    gap = np.abs(poisson[np.arange(len(out)), favorite] - elo[np.arange(len(out)), favorite])
    return out.assign(**_columns("final", calibrated), models_disagree=gap > 0.10)
