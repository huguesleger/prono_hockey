import numpy as np

from prono.models.frame import AWAY, DRAW, HOME


def log_loss(p: np.ndarray, y: np.ndarray) -> float:
    return float(-np.mean(np.log(np.clip(p[np.arange(len(y)), y], 1e-12, 1))))


def brier(p: np.ndarray, y: np.ndarray) -> float:
    onehot = np.eye(3)[y]
    return float(np.mean(np.sum((p - onehot) ** 2, axis=1)))


def accuracy(p: np.ndarray, y: np.ndarray) -> float:
    return float(np.mean(np.argmax(p, axis=1) == y))


def double_chance_accuracy(p: np.ndarray, y: np.ndarray) -> float:
    favorite = np.where(p[:, HOME] >= p[:, AWAY], HOME, AWAY)
    return float(np.mean((y == favorite) | (y == DRAW)))


def calibration_error(p: np.ndarray, y: np.ndarray, bins: int = 10) -> tuple[float, float]:
    errors, weights = [], []
    for k in (HOME, DRAW, AWAY):
        edges = np.quantile(p[:, k], np.linspace(0, 1, bins + 1))
        index = np.clip(np.searchsorted(edges, p[:, k], side="right") - 1, 0, bins - 1)
        for b in range(bins):
            mask = index == b
            if mask.sum() > 0:
                errors.append(abs(p[mask, k].mean() - np.mean(y[mask] == k)))
                weights.append(mask.sum())
    return float(np.average(errors, weights=weights) * 100), float(np.max(errors) * 100)


def summary(p: np.ndarray, y: np.ndarray) -> dict[str, float]:
    mean_err, max_err = calibration_error(p, y)
    return {
        "matchs": len(y),
        "log_loss": log_loss(p, y),
        "brier": brier(p, y),
        "reussite_1n2": accuracy(p, y),
        "reussite_double_chance": double_chance_accuracy(p, y),
        "p_nul_moyenne": float(p[:, DRAW].mean()),
        "nuls_reels": float(np.mean(y == DRAW)),
        "calibration_ecart_moyen_pts": mean_err,
        "calibration_ecart_max_pts": max_err,
    }


def calibration_noise(p: np.ndarray, sims: int = 200, seed: int = 0) -> tuple[float, float]:
    rng = np.random.default_rng(seed)
    cumulative = p.cumsum(axis=1)
    errors = [
        calibration_error(p, (rng.random((len(p), 1)) > cumulative).sum(axis=1).clip(max=2))[0] for _ in range(sims)
    ]
    return float(np.median(errors)), float(np.percentile(errors, 95))
