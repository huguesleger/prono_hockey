from collections.abc import Mapping
from dataclasses import dataclass

import numpy as np
import pandas as pd

from prono.models.xg import XgModel, goalie_game_xg, team_game_xg

DAY_SHIFT = pd.Timedelta(hours=8)
HOME, DRAW, AWAY = 0, 1, 2


@dataclass(frozen=True)
class GoalieSettings:
    half_life_days: float = 365.0
    prior_shots: float = 600.0


def game_day(start: pd.Series) -> pd.Series:
    return (start - DAY_SHIFT).dt.tz_convert(None).dt.normalize()


def outcome(home: pd.Series, away: pd.Series) -> pd.Series:
    return pd.Series(np.select([home > away, home == away], [HOME, DRAW], AWAY), index=home.index)


def _rest(frame: pd.DataFrame) -> pd.DataFrame:
    long = pd.concat(
        [
            frame[["id", "day", "home_team_id"]].rename(columns={"home_team_id": "team"}).assign(is_home=1),
            frame[["id", "day", "away_team_id"]].rename(columns={"away_team_id": "team"}).assign(is_home=0),
        ]
    ).sort_values(["team", "day", "id"])
    long["rest"] = long.groupby("team")["day"].diff().dt.days.clip(upper=5).fillna(5)
    wide = long.pivot_table(index="id", columns="is_home", values="rest")
    return pd.DataFrame({"home_rest": wide[1], "away_rest": wide[0]})


def _starters(goalies: pd.DataFrame) -> pd.DataFrame:
    starters = goalies[goalies["starter"] == 1]
    return starters.pivot_table(index="game_id", columns="team_id", values="player_id", aggfunc="first")


def goalie_quality(frame: pd.DataFrame, per_game: pd.DataFrame, settings: GoalieSettings) -> pd.DataFrame:
    decay = np.log(2) / settings.half_life_days
    stats: dict[int, tuple[float, float, float, pd.Timestamp]] = {}
    usual: dict[int, tuple[float, float, pd.Timestamp]] = {}
    by_game = {gid: g for gid, g in per_game.groupby("game_id")}
    rows = []

    def quality(goalie: float, day: pd.Timestamp) -> float:
        if np.isnan(goalie) or int(goalie) not in stats:
            return 0.0
        xga, ga, shots, last = stats[int(goalie)]
        factor = np.exp(-decay * (day - last).days)
        return (xga - ga) * factor / (shots * factor + settings.prior_shots)

    def team_usual(team: int) -> float:
        total, weight, _ = usual.get(team, (0.0, 0.0, None))
        return total / weight if weight > 0 else 0.0

    for game in frame.itertuples():
        day = game.day
        home_q = quality(game.home_starter, day)
        away_q = quality(game.away_starter, day)
        rows.append(
            (
                game.id,
                home_q,
                away_q,
                home_q - team_usual(game.home_team_id),
                away_q - team_usual(game.away_team_id),
            )
        )
        for team, q in ((game.home_team_id, home_q), (game.away_team_id, away_q)):
            total, weight, last = usual.get(team, (0.0, 0.0, day))
            factor = np.exp(-decay * 4 * (day - last).days)
            usual[team] = (total * factor + q, weight * factor + 1.0, day)
        for line in by_game.get(game.id, pd.DataFrame()).itertuples():
            xga, ga, shots, last = stats.get(int(line.player_id), (0.0, 0.0, 0.0, day))
            factor = np.exp(-decay * (day - last).days)
            stats[int(line.player_id)] = (
                xga * factor + line.xga,
                ga * factor + line.ga,
                shots * factor + line.shots,
                day,
            )
    return pd.DataFrame(rows, columns=["id", "home_gq", "away_gq", "home_gdq", "away_gdq"]).set_index("id")


def _goalie_games_without_xg(shots: pd.DataFrame, train_ids: set[int]) -> pd.DataFrame:
    faced = shots[shots["goalie_id"].notna() & shots["kind"].isin(["goal", "shot-on-goal"])]
    train = faced[faced["game_id"].isin(train_ids)]
    goal_rate = float(train["kind"].eq("goal").mean()) if len(train) else float(faced["kind"].eq("goal").mean())
    per_game = (
        faced.assign(goal=faced["kind"].eq("goal").astype(float))
        .groupby(["game_id", "goalie_id"])
        .agg(ga=("goal", "sum"), shots=("goal", "size"))
        .reset_index()
        .rename(columns={"goalie_id": "player_id"})
    )
    return per_game.assign(xga=per_game["shots"] * goal_rate)


def _goalie_games_from_stats(goalies: pd.DataFrame, train_ids: set[int]) -> pd.DataFrame:
    faced = goalies[goalies["shots_against"] > 0]
    train = faced[faced["game_id"].isin(train_ids)]
    reference = train if len(train) else faced
    goal_rate = float(reference["goals_against"].sum() / max(reference["shots_against"].sum(), 1))
    per_game = faced.rename(columns={"goals_against": "ga", "shots_against": "shots"})[
        ["game_id", "player_id", "ga", "shots"]
    ].astype({"ga": float, "shots": float})
    return per_game.assign(xga=per_game["shots"] * goal_rate)


UPCOMING_STATES = {"FUT", "PRE", "LIVE", "CRIT"}
RECENT_STARTS = 5


def announce_starters(frame: pd.DataFrame, announced: Mapping[tuple[int, int], int]) -> pd.DataFrame:
    filled = frame.copy()
    upcoming = filled["is_upcoming"] == 1
    for side in ("home", "away"):
        keys = zip(filled["id"], filled[f"{side}_team_id"], strict=True)
        values = pd.Series([announced.get((int(g), int(t)), np.nan) for g, t in keys], index=filled.index)
        filled[f"{side}_starter"] = filled[f"{side}_starter"].where(~upcoming | values.isna(), values)
    return filled


def probable_starters(frame: pd.DataFrame) -> pd.DataFrame:
    played = frame[frame["is_upcoming"] == 0]
    long = pd.concat(
        [
            played[["day", "home_team_id", "home_starter"]].set_axis(["day", "team", "starter"], axis=1),
            played[["day", "away_team_id", "away_starter"]].set_axis(["day", "team", "starter"], axis=1),
        ]
    ).dropna()
    by_team = {team: g.sort_values("day") for team, g in long.groupby("team")}
    filled = frame.copy()
    for index, game in frame[frame["is_upcoming"] == 1].iterrows():
        for side in ("home", "away"):
            history = by_team.get(game[f"{side}_team_id"])
            if history is None or not np.isnan(game[f"{side}_starter"]):
                continue
            recent = history[history["day"] < game["day"]].tail(RECENT_STARTS)
            if recent.empty:
                continue
            counts = recent["starter"].value_counts()
            last = recent.iloc[-1]
            tired = (game["day"] - last["day"]).days <= 1 and len(counts) > 1
            choice = counts.drop(last["starter"]).index[0] if tired else counts.index[0]
            filled.at[index, f"{side}_starter"] = choice
    return filled


def build_frame(
    games: pd.DataFrame,
    goalies: pd.DataFrame,
    shots: pd.DataFrame,
    xg_train_seasons: set[int],
    goalie_settings: GoalieSettings = GoalieSettings(),
    use_xg: bool = True,
    include_upcoming: bool = False,
    announced: Mapping[tuple[int, int], int] | None = None,
) -> pd.DataFrame:
    upcoming = games["home_goals_60"].isna() & games["state"].isin(UPCOMING_STATES)
    final = games[games["home_goals_60"].notna() | (upcoming & include_upcoming)].copy()
    final["is_upcoming"] = final["home_goals_60"].isna().astype(int)
    final["day"] = game_day(final["start_time_utc"])
    final = final.sort_values(["start_time_utc", "id"]).reset_index(drop=True)
    train_ids = set(final.loc[final["season"].isin(xg_train_seasons) & (final["is_upcoming"] == 0), "id"])
    starters = _starters(goalies)
    final["home_starter"] = [
        starters.at[g, h] if g in starters.index and h in starters.columns else np.nan
        for g, h in zip(final["id"], final["home_team_id"], strict=True)
    ]
    final["away_starter"] = [
        starters.at[g, a] if g in starters.index and a in starters.columns else np.nan
        for g, a in zip(final["id"], final["away_team_id"], strict=True)
    ]
    final["home_goals_nen"] = final["home_goals_60"] - final["home_empty_net_60"].fillna(0)
    final["away_goals_nen"] = final["away_goals_60"] - final["away_empty_net_60"].fillna(0)
    if use_xg:
        xg_model = XgModel().fit(shots[shots["game_id"].isin(train_ids)])
        final = final.join(team_game_xg(shots, xg_model), on="id")
        final[["home_xg", "away_xg"]] = final[["home_xg", "away_xg"]].fillna(final[["home_xg", "away_xg"]].mean())
        per_goalie = goalie_game_xg(shots, xg_model)
    else:
        final["home_xg"] = final["home_goals_nen"].astype(float)
        final["away_xg"] = final["away_goals_nen"].astype(float)
        per_goalie = (
            _goalie_games_without_xg(shots, train_ids) if len(shots) else _goalie_games_from_stats(goalies, train_ids)
        )
    final = final.join(_rest(final), on="id")
    final["outcome"] = outcome(final["home_goals_60"], final["away_goals_60"]).where(final["is_upcoming"] == 0)
    final = probable_starters(announce_starters(final, announced or {})) if include_upcoming else final
    quality = goalie_quality(final, per_goalie, goalie_settings)
    return final.join(quality, on="id")
