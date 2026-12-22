import json
from dataclasses import asdict
from pathlib import Path

from prono.backtest.walk_forward import ModelParams
from prono.config import BACKEND_ROOT
from prono.models.elo import EloParams
from prono.models.poisson import PoissonParams

PARAMS_DIR = BACKEND_ROOT / "params"


def params_path(league: str, version: str) -> Path:
    return PARAMS_DIR / f"{league.lower()}_{version}.json"


def save_params(league: str, version: str, params: ModelParams, extra: dict) -> Path:
    path = params_path(league, version)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps({"version": version, **asdict(params), **extra}, indent=2, ensure_ascii=False))
    return path


def load_params(league: str, version: str) -> ModelParams:
    raw = json.loads(params_path(league, version).read_text())
    return ModelParams(
        poisson=PoissonParams(**raw["poisson"]),
        elo=EloParams(**raw["elo"]),
        ensemble_weight=raw["ensemble_weight"],
        elo_window_days=raw["elo_window_days"],
        naive_window_days=raw["naive_window_days"],
        calibrate=raw.get("calibrate", False),
    )
