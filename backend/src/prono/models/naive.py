import numpy as np
import pandas as pd

from prono.models.frame import AWAY, DRAW, HOME


def naive_probabilities(train: pd.DataFrame) -> np.ndarray:
    counts = train["outcome"].value_counts()
    total = max(len(train), 1)
    return np.array([counts.get(k, 0) / total for k in (HOME, DRAW, AWAY)])
