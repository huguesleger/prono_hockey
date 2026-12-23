from dataclasses import dataclass
from datetime import datetime

import numpy as np
import pandas as pd

from prono.models.scorers import (
    ScorerParams,
    fit_priors,
    player_game_frame,
    scorer_features,
    scorer_probability,
    team_goal_frame,
)
from prono.models.xg import XgModel
from prono.storage.base import HistoryStore, LineupReport, StoredScorer


@dataclass(frozen=True)
class UpcomingSide:
    game_id: int
    team_id: int
    start: pd.Timestamp
    season: int
    is_home: int
    lam_team: float


MIN_DRESSED = 12


def probable_lineup(
    played: pd.DataFrame, team_id: int, before: pd.Timestamp, report: LineupReport | None = None
) -> pd.DataFrame:
    past = played[played["start_time_utc"] < before]
    if report is not None and len(report.dressed) >= MIN_DRESSED:
        known = past[past["player_id"].isin(report.dressed)].sort_values("start_time_utc")
        return known.drop_duplicates("player_id", keep="last")
    team = past[past["team_id"] == team_id]
    if team.empty:
        return team
    last = team[team["start_time_utc"] == team["start_time_utc"].max()].drop_duplicates("player_id")
    injured = set(report.injured) if report is not None else set()
    return last[~last["player_id"].isin(injured)]


def _upcoming_rows(played: pd.DataFrame, sides: list[UpcomingSide], lineups: dict[int, LineupReport]) -> pd.DataFrame:
    rows = [
        probable_lineup(played, side.team_id, side.start, lineups.get(side.team_id))[
            ["player_id", "position", "group", "name"]
        ].assign(
            game_id=side.game_id,
            team_id=side.team_id,
            season=side.season,
            start_time_utc=side.start,
            is_home=side.is_home,
            is_upcoming=1,
            lam_team=side.lam_team,
        )
        for side in sides
    ]
    return pd.concat(rows, ignore_index=True) if rows else pd.DataFrame()


def predict_scorers(
    store: HistoryStore,
    league: str,
    train_seasons: set[int],
    params: ScorerParams,
    sides: list[UpcomingSide],
    model_version: str,
    computed_at: datetime,
    lineups: dict[int, LineupReport] | None = None,
) -> list[StoredScorer]:
    games = store.games_frame(league)
    shots = store.shots_frame(league)
    train_ids = games.loc[games["season"].isin(train_seasons), "id"]
    xg = None if params.per_game else XgModel().fit(shots[shots["game_id"].isin(train_ids)])
    played = player_game_frame(
        store.player_games_frame(league), games, shots, store.goals_frame(league), xg, params.per_game
    )
    upcoming = _upcoming_rows(played, sides, lineups or {})
    if upcoming.empty:
        return []
    upcoming["day"] = (upcoming["start_time_utc"] - pd.Timedelta(hours=8)).dt.tz_convert(None).dt.normalize()
    frame = pd.concat([played, upcoming], ignore_index=True)
    team_goals = team_goal_frame(games)
    priors = fit_priors(frame, team_goals, train_seasons, params.goal_weight)
    features = scorer_features(frame, team_goals, priors, params)
    target = features[features["is_upcoming"] == 1]
    probability = scorer_probability(target, target["lam_team"].to_numpy(dtype=float), params)
    return [
        StoredScorer(
            game_id=int(row.game_id),
            player_id=int(row.player_id),
            computed_at=computed_at.isoformat(),
            start_time_utc=row.start_time_utc.tz_convert("UTC").isoformat(),
            model_version=model_version,
            team_id=int(row.team_id),
            probability=round(float(p), 4),
        )
        for row, p in zip(target.itertuples(), probability, strict=True)
        if np.isfinite(p)
    ]
