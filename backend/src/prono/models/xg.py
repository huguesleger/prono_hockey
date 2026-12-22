import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression

UNBLOCKED = {"goal", "shot-on-goal", "missed-shot"}
SHOT_TYPES = ("wrist", "snap", "slap", "backhand", "tip-in", "deflected", "wrap-around")
REBOUND_SECONDS = 3
NET_X = 89.0


def shot_features(shots: pd.DataFrame) -> pd.DataFrame:
    x = shots["x"].abs()
    toward = np.where(shots["zone"].eq("D"), NET_X + x, (NET_X - x).abs())
    y = shots["y"].abs()
    distance = np.hypot(toward, y)
    angle = np.degrees(np.arctan2(y, toward.clip(min=0.1)))
    previous = shots.groupby(["game_id", "period"])
    same_team = previous["team_id"].shift(1).eq(shots["team_id"])
    gap = shots["seconds_in_period"] - previous["seconds_in_period"].shift(1)
    rebound = same_team & gap.le(REBOUND_SECONDS)
    features = pd.DataFrame(
        {
            "distance": distance,
            "log_distance": np.log1p(distance),
            "angle": angle,
            "rebound": rebound.astype(float),
            "pp": shots["strength"].eq("PP").astype(float),
            "sh": shots["strength"].eq("SH").astype(float),
        },
        index=shots.index,
    )
    for shot_type in SHOT_TYPES:
        features[f"type_{shot_type}"] = shots["shot_type"].eq(shot_type).astype(float)
    return features


def unblocked_regulation(shots: pd.DataFrame) -> pd.DataFrame:
    keep = shots["kind"].isin(UNBLOCKED) & shots["period_type"].eq("REG") & shots["empty_net"].eq(0)
    return shots[keep]


class XgModel:
    def __init__(self) -> None:
        self._model = LogisticRegression(max_iter=2000)

    def fit(self, shots: pd.DataFrame) -> "XgModel":
        train = unblocked_regulation(shots)
        self._model.fit(shot_features(train).to_numpy(), train["kind"].eq("goal").to_numpy())
        return self

    def predict(self, shots: pd.DataFrame) -> pd.Series:
        return pd.Series(self._model.predict_proba(shot_features(shots).to_numpy())[:, 1], index=shots.index)


def team_game_xg(shots: pd.DataFrame, model: XgModel) -> pd.DataFrame:
    unblocked = unblocked_regulation(shots)
    return (
        unblocked.assign(xg=model.predict(unblocked))
        .groupby(["game_id", "is_home"])["xg"]
        .sum()
        .unstack("is_home")
        .rename(columns={1: "home_xg", 0: "away_xg"})
        .fillna(0.0)
    )


def goalie_game_xg(shots: pd.DataFrame, model: XgModel) -> pd.DataFrame:
    unblocked = shots[shots["kind"].isin(UNBLOCKED) & shots["goalie_id"].notna()]
    return (
        unblocked.assign(xg=model.predict(unblocked), goal=unblocked["kind"].eq("goal").astype(float))
        .groupby(["game_id", "goalie_id"])[["xg", "goal"]]
        .sum()
        .reset_index()
        .rename(columns={"goalie_id": "player_id", "xg": "xga", "goal": "ga"})
        .assign(shots=lambda f: unblocked.groupby(["game_id", "goalie_id"]).size().to_numpy())
    )
