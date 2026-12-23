from dataclasses import dataclass

import numpy as np
import pandas as pd

from prono.models.frame import game_day
from prono.models.xg import UNBLOCKED, XgModel

DEFENSE = "D"
FORWARD = "F"


@dataclass(frozen=True)
class ScorerParams:
    half_life_days: float = 365.0
    prior_minutes: float = 300.0
    goal_weight: float = 0.5
    team_exponent: float = 1.0
    scale: float = 1.0
    toi_games: int = 10
    include_overtime: bool = True
    per_game: bool = False


@dataclass(frozen=True)
class ScorerPriors:
    rate: dict[str, float]
    toi: dict[str, float]
    team_goals: float


def _group(position: pd.Series) -> pd.Series:
    return position.map(lambda p: DEFENSE if p == DEFENSE else FORWARD)


def player_game_frame(
    stats: pd.DataFrame,
    games: pd.DataFrame,
    shots: pd.DataFrame,
    goals: pd.DataFrame,
    xg_model: XgModel | None,
    per_game: bool = False,
) -> pd.DataFrame:
    played = games[games["home_goals_60"].notna()]
    info = played[["id", "season", "start_time_utc", "home_team_id"]].rename(columns={"id": "game_id"})
    frame = stats.merge(info, on="game_id")
    frame["is_home"] = (frame["team_id"] == frame["home_team_id"]).astype(int)
    scored = goals[goals["scorer_id"].notna()]
    empty_net = scored[scored["empty_net"] == 1].groupby(["game_id", "scorer_id"]).size().rename("en_goals")
    regulation = scored[scored["period_type"] == "REG"].groupby(["game_id", "scorer_id"]).size().rename("reg_goals")
    keys = pd.MultiIndex.from_frame(frame[["game_id", "player_id"]].astype({"player_id": float}))
    frame["ixg"] = _individual_xg(shots, xg_model).reindex(keys).fillna(0.0).to_numpy()
    frame["goals_nen"] = frame["goals"] - empty_net.reindex(keys).fillna(0).to_numpy()
    frame["goals_reg"] = regulation.reindex(keys).fillna(0).to_numpy()
    frame["group"] = _group(frame["position"])
    frame["toi"] = 1.0 if per_game else frame["toi_seconds"] / 60.0
    frame["day"] = game_day(frame["start_time_utc"])
    frame["is_upcoming"] = 0
    return frame.drop(columns=["home_team_id"]).sort_values(["day", "game_id", "player_id"]).reset_index(drop=True)


def _individual_xg(shots: pd.DataFrame, xg_model: XgModel | None) -> pd.Series:
    if xg_model is None:
        return pd.Series(dtype=float, index=pd.MultiIndex.from_tuples([], names=["game_id", "shooter_id"]))
    unblocked = shots[shots["kind"].isin(UNBLOCKED) & shots["empty_net"].eq(0) & shots["shooter_id"].notna()]
    return unblocked.assign(xg=xg_model.predict(unblocked)).groupby(["game_id", "shooter_id"])["xg"].sum().rename("ixg")


def team_goal_frame(games: pd.DataFrame) -> pd.DataFrame:
    played = games[games["home_goals_60"].notna()]
    day = game_day(played["start_time_utc"])
    home = pd.DataFrame(
        {
            "team_id": played["home_team_id"],
            "day": day,
            "goals": played["home_goals_60"] - played["home_empty_net_60"].fillna(0),
        }
    )
    away = pd.DataFrame(
        {
            "team_id": played["away_team_id"],
            "day": day,
            "goals": played["away_goals_60"] - played["away_empty_net_60"].fillna(0),
        }
    )
    return pd.concat([home, away]).sort_values("day").reset_index(drop=True)


def fit_priors(
    frame: pd.DataFrame, team_goals: pd.DataFrame, train_seasons: set[int], goal_weight: float
) -> ScorerPriors:
    train = frame[frame["season"].isin(train_seasons) & (frame["is_upcoming"] == 0)]
    blend = goal_weight * train["goals_nen"] + (1 - goal_weight) * train["ixg"]
    by_group = train.assign(blend=blend).groupby("group")
    rate = (by_group["blend"].sum() / by_group["toi"].sum()).to_dict()
    toi = by_group["toi"].mean().to_dict()
    train_days = train["day"]
    team_train = team_goals[(team_goals["day"] >= train_days.min()) & (team_goals["day"] <= train_days.max())]
    return ScorerPriors(rate=rate, toi=toi, team_goals=float(team_train["goals"].mean()))


def decayed_prior_sums(keys: np.ndarray, days: np.ndarray, values: np.ndarray, half_life: float) -> np.ndarray:
    decay = np.log(2) / half_life
    order = np.lexsort((days, keys))
    out = np.zeros_like(values, dtype=float)
    running = np.zeros(values.shape[1])
    previous_key, previous_day = None, 0.0
    for index in order:
        key, day = keys[index], days[index]
        running = np.zeros(values.shape[1]) if key != previous_key else running * np.exp(-decay * (day - previous_day))
        out[index] = running
        running = running + values[index]
        previous_key, previous_day = key, day
    return out


def _days(series: pd.Series) -> np.ndarray:
    return ((series - pd.Timestamp("2000-01-01")).dt.days).to_numpy(dtype=float)


def _recent_toi(frame: pd.DataFrame, games: int) -> pd.Series:
    ordered = frame.sort_values(["player_id", "day", "game_id"])
    by_player = ordered.groupby("player_id")["toi"]
    total = pd.Series(0.0, index=ordered.index)
    weight = pd.Series(0.0, index=ordered.index)
    for lag in range(1, games + 1):
        past = by_player.shift(lag)
        total += past.fillna(0.0) * (games + 1 - lag)
        weight += past.notna() * (games + 1 - lag)
    return (total / weight.replace(0.0, np.nan)).reindex(frame.index)


def scorer_features(
    frame: pd.DataFrame, team_goals: pd.DataFrame, priors: ScorerPriors, params: ScorerParams
) -> pd.DataFrame:
    played = frame["is_upcoming"] == 0
    values = np.column_stack(
        [
            np.where(played, frame["goals_nen"], 0.0),
            np.where(played, frame["ixg"], 0.0),
            np.where(played, frame["toi"], 0.0),
        ]
    ).astype(float)
    sums = decayed_prior_sums(frame["player_id"].to_numpy(), _days(frame["day"]), values, params.half_life_days)
    prior_rate = frame["group"].map(priors.rate).to_numpy()
    blend = params.goal_weight * sums[:, 0] + (1 - params.goal_weight) * sums[:, 1]
    rate = (blend + params.prior_minutes * prior_rate) / (sums[:, 2] + params.prior_minutes)
    toi = _recent_toi(frame.assign(toi=frame["toi"].where(played)), params.toi_games)
    toi = toi.fillna(frame["group"].map(priors.toi))
    team_values = team_goals[["goals"]].assign(n=1.0).to_numpy(dtype=float)
    combined_keys = np.concatenate([team_goals["team_id"].to_numpy(), frame["team_id"].to_numpy()])
    combined_days = np.concatenate([_days(team_goals["day"]), _days(frame["day"]) - 0.5])
    combined_values = np.vstack([team_values, np.zeros((len(frame), 2))])
    team_sums = decayed_prior_sums(combined_keys, combined_days, combined_values, params.half_life_days)[
        len(team_goals) :
    ]
    baseline = (team_sums[:, 0] + priors.team_goals) / (team_sums[:, 1] + 1.0)
    return frame.assign(rate=rate, toi_pred=toi.to_numpy(), team_baseline=baseline)


def scorer_probability(features: pd.DataFrame, lam_team: np.ndarray, params: ScorerParams) -> np.ndarray:
    factor = (lam_team / features["team_baseline"].to_numpy()) ** params.team_exponent
    lam = params.scale * features["rate"].to_numpy() * features["toi_pred"].to_numpy() * factor
    return 1.0 - np.exp(-lam)


def target(frame: pd.DataFrame, params: ScorerParams) -> np.ndarray:
    goals = frame["goals"] if params.include_overtime else frame["goals_reg"]
    return (goals.to_numpy() > 0).astype(float)
