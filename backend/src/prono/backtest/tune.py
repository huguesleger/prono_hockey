import argparse
import logging
from concurrent.futures import ProcessPoolExecutor
from dataclasses import replace

import numpy as np
import pandas as pd

from prono.backtest.metrics import log_loss
from prono.backtest.walk_forward import LEAGUES, LeagueConfig, ModelParams, load_frame, probabilities, walk_forward
from prono.models.elo import EloParams
from prono.models.params_store import save_params
from prono.models.poisson import PoissonParams, outcome_probabilities

log = logging.getLogger(__name__)

POISSON_GRID = {
    "half_life_days": [60.0, 90.0, 120.0, 180.0, 240.0],
    "ridge": [0.25, 0.5, 1.0, 2.0, 4.0],
    "xg_weight": [0.3, 0.5, 0.6, 0.7, 0.85],
    "season_carry": [0.1, 0.2, 0.3, 0.4, 0.6],
}
MAGNUS_POISSON_GRID = {
    "half_life_days": [60.0, 120.0, 240.0, 365.0, 540.0],
    "ridge": [1.0, 2.0, 5.0, 10.0, 20.0, 40.0],
    "xg_weight": [0.0],
    "season_carry": [0.2, 0.4, 0.6, 0.8, 1.0],
}
POISSON_GRIDS = {"NHL": POISSON_GRID, "MAGNUS": MAGNUS_POISSON_GRID, "DEL": MAGNUS_POISSON_GRID}
ELO_GRID = {
    "k": [3.0, 5.0, 8.0, 12.0],
    "home_advantage": [0.0, 8.0, 15.0, 25.0],
    "season_revert": [0.4, 0.5, 0.65, 0.8],
    "margin_weight": [0.0, 0.5, 1.0, 1.5, 2.0],
}
RHO_GRID = np.linspace(-0.3, 0.3, 13)
INFLATION_GRID = np.linspace(0.0, 0.8, 17)
WEIGHT_GRID = np.linspace(0.0, 1.0, 21)

_FRAME: pd.DataFrame | None = None
_SEASONS: tuple[int, ...] = ()


def _init(frame: pd.DataFrame, seasons: tuple[int, ...]) -> None:
    global _FRAME, _SEASONS
    _FRAME = frame
    _SEASONS = seasons


def _poisson_loss(params: PoissonParams) -> tuple[PoissonParams, float]:
    preds = walk_forward(_FRAME, _SEASONS, ModelParams(poisson=params))
    lam_h, lam_a = preds["lam_home"].to_numpy(), preds["lam_away"].to_numpy()
    y = preds["outcome"].to_numpy()
    return params, min(log_loss(outcome_probabilities(lam_h, lam_a, 0.0, i), y) for i in INFLATION_GRID[::2])


def _elo_loss(params: EloParams) -> tuple[EloParams, float]:
    preds = walk_forward(_FRAME, _SEASONS, ModelParams(elo=params))
    return params, log_loss(probabilities(preds, "elo"), preds["outcome"].to_numpy())


def _coordinate_search(pool, start, grid, evaluate, rounds: int = 2):
    best, best_loss = start, None
    for _ in range(rounds):
        for name, values in grid.items():
            candidates = [replace(best, **{name: v}) for v in values]
            results = list(pool.map(evaluate, candidates))
            for candidate, loss in results:
                log.info("%s=%s -> %.5f", name, getattr(candidate, name), loss)
            best, best_loss = min(results, key=lambda r: r[1])
            log.info("meilleur %s : %s (%.5f)", name, getattr(best, name), best_loss)
    return best, best_loss


def main() -> None:
    parser = argparse.ArgumentParser(description="Règle les paramètres sur les saisons de réglage")
    parser.add_argument("--league", default="NHL", choices=sorted(LEAGUES))
    parser.add_argument("--version", default="v1")
    parser.add_argument("--workers", type=int, default=6)
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    logging.getLogger("prono.backtest.walk_forward").setLevel(logging.WARNING)
    league: LeagueConfig = LEAGUES[args.league]
    seasons = league.tune_seasons
    frame = load_frame(league)
    with ProcessPoolExecutor(max_workers=args.workers, initializer=_init, initargs=(frame, seasons)) as pool:
        start = PoissonParams() if league.use_xg else PoissonParams(xg_weight=0.0, ridge=10.0, half_life_days=240.0)
        poisson, poisson_loss = _coordinate_search(pool, start, POISSON_GRIDS[league.code], _poisson_loss)
        elo, elo_loss = _coordinate_search(pool, EloParams(), ELO_GRID, _elo_loss)
    preds = walk_forward(frame, seasons, ModelParams(poisson=poisson, elo=elo))
    y = preds["outcome"].to_numpy()
    lam_h, lam_a = preds["lam_home"].to_numpy(), preds["lam_away"].to_numpy()
    draw_losses = {
        (rho, inflation): log_loss(outcome_probabilities(lam_h, lam_a, rho, inflation), y)
        for rho in RHO_GRID
        for inflation in INFLATION_GRID
    }
    rho, inflation = (float(v) for v in min(draw_losses, key=draw_losses.get))
    preds = preds.assign(
        **{
            f"poisson_{c}": v
            for c, v in zip(("p1", "pn", "p2"), outcome_probabilities(lam_h, lam_a, rho, inflation).T, strict=True)
        }
    )
    weight_losses = {
        w: log_loss(w * probabilities(preds, "poisson") + (1 - w) * probabilities(preds, "elo"), y) for w in WEIGHT_GRID
    }
    weight = float(min(weight_losses, key=weight_losses.get))
    params = ModelParams(poisson=replace(poisson, rho=rho, draw_inflation=inflation), elo=elo, ensemble_weight=weight)
    path = save_params(
        league.code,
        args.version,
        params,
        {
            "reglage": {
                "saisons": list(seasons),
                "log_loss_poisson": poisson_loss,
                "log_loss_elo": elo_loss,
                "log_loss_assemblage": weight_losses[weight],
            }
        },
    )
    log.info("paramètres enregistrés dans %s", path)


if __name__ == "__main__":
    main()
