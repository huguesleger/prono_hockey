from dataclasses import dataclass

import numpy as np
from scipy.optimize import minimize_scalar
from sklearn.isotonic import IsotonicRegression

from prono.models.frame import DRAW


def _normalize(p: np.ndarray) -> np.ndarray:
    p = np.clip(p, 1e-6, 1)
    return p / p.sum(axis=1, keepdims=True)


@dataclass(frozen=True)
class Calibrator:
    draw: IsotonicRegression | None
    temperature: float

    def apply(self, p: np.ndarray) -> np.ndarray:
        p = _normalize(p)
        if self.draw is not None:
            new_draw = np.clip(self.draw.predict(p[:, 1]), 0.05, 0.6)
            rest = (1 - new_draw) / (p[:, 0] + p[:, 2])
            p = np.column_stack([p[:, 0] * rest, new_draw, p[:, 2] * rest])
        logits = np.log(p) / self.temperature
        e = np.exp(logits - logits.max(axis=1, keepdims=True))
        return e / e.sum(axis=1, keepdims=True)


IDENTITY = Calibrator(draw=None, temperature=1.0)


def fit_calibrator(p: np.ndarray, outcome: np.ndarray, min_samples: int = 800) -> Calibrator:
    if len(outcome) < min_samples:
        return IDENTITY
    p = _normalize(p)
    draw = IsotonicRegression(out_of_bounds="clip", y_min=0.05, y_max=0.6).fit(p[:, 1], outcome == DRAW)
    partial = Calibrator(draw=draw, temperature=1.0).apply(p)
    picked = np.log(partial[np.arange(len(outcome)), outcome])

    def loss(t: float) -> float:
        logits = np.log(partial) / t
        logits -= logits.max(axis=1, keepdims=True)
        log_p = logits - np.log(np.exp(logits).sum(axis=1, keepdims=True))
        return -log_p[np.arange(len(outcome)), outcome].mean()

    t = minimize_scalar(loss, bounds=(0.5, 2.0), method="bounded").x
    return Calibrator(draw=draw, temperature=float(t)) if loss(t) <= -picked.mean() else Calibrator(draw, 1.0)
