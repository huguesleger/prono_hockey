from dataclasses import dataclass
from enum import IntEnum

import numpy as np
import pandas as pd


class Confidence(IntEnum):
    LOW = 0
    MEDIUM = 1
    HIGH = 2


@dataclass(frozen=True)
class Thresholds:
    clear_favorite: float = 0.50
    slight_favorite: float = 0.42
    close_draw: float = 0.26
    close_gap: float = 0.06
    safe_double_chance: float = 0.75


@dataclass(frozen=True)
class Decision:
    pick: str
    double_chance: str | None
    double_chance_safe: bool
    confidence: Confidence
    close_game: bool


def decide(p1: float, pn: float, p2: float, models_disagree: bool, t: Thresholds = Thresholds()) -> Decision:
    home_favorite = p1 >= p2
    favorite = max(p1, p2)
    pick = "1" if home_favorite else "2"
    double = "1N" if home_favorite else "N2"
    close = pn >= t.close_draw and abs(p1 - p2) <= t.close_gap
    safe = favorite + pn >= t.safe_double_chance
    base = (
        Confidence.LOW
        if close
        else Confidence.HIGH
        if favorite >= t.clear_favorite
        else Confidence.MEDIUM
        if favorite >= t.slight_favorite
        else Confidence.LOW
    )
    confidence = Confidence(max(base - 1, 0)) if models_disagree else base
    return Decision(
        pick=pick,
        double_chance=double if (safe or base < Confidence.HIGH) else None,
        double_chance_safe=safe,
        confidence=confidence,
        close_game=close,
    )


def decide_frame(predictions: pd.DataFrame, t: Thresholds = Thresholds()) -> pd.DataFrame:
    decisions = [
        decide(row.final_p1, row.final_pn, row.final_p2, bool(row.models_disagree), t)
        for row in predictions.itertuples()
    ]
    return predictions.assign(
        pick=[d.pick for d in decisions],
        double_chance=[d.double_chance for d in decisions],
        double_chance_safe=[d.double_chance_safe for d in decisions],
        confidence=[d.confidence.name for d in decisions],
        close_game=[d.close_game for d in decisions],
    )


def hit(pick: pd.Series, outcome: pd.Series) -> np.ndarray:
    result = outcome.map({0: "1", 1: "N", 2: "2"})
    return np.array([r in p for p, r in zip(pick, result, strict=True)])
