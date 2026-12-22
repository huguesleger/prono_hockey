from collections.abc import Iterable
from typing import Protocol

import pandas as pd
from pydantic import BaseModel

from prono.ingest.nhl_models import BoxScore, GameInfo, PlayByPlay, RegulationScore


class StoredPrediction(BaseModel):
    game_id: int
    model_version: str
    computed_at: str
    start_time_utc: str
    p1: float
    pn: float
    p2: float
    pick: str
    double_chance: str | None
    confidence: str
    payload: str


class StoredScorer(BaseModel):
    game_id: int
    player_id: int
    computed_at: str
    start_time_utc: str
    model_version: str
    team_id: int
    probability: float


class ReplayPrediction(BaseModel):
    game_id: int
    model_version: str
    p1: float
    pn: float
    p2: float
    models_disagree: bool


class GoalieReport(BaseModel):
    game_id: int
    team_id: int
    fetched_at: str
    goalie_id: int | None
    goalie_name: str
    status: str


class LineupReport(BaseModel):
    team_id: int
    fetched_at: str
    source_updated_at: str | None
    dressed: list[int]
    injured: list[int]
    unmatched: list[str]


class PlayerEntry(BaseModel):
    id: int
    first_name: str
    last_name: str
    position: str
    last_team_id: int | None


class HistoryStore(Protocol):
    def save_schedule(self, league: str, games: Iterable[GameInfo]) -> None: ...

    def save_final_game(
        self,
        league: str,
        game: GameInfo,
        pbp: PlayByPlay,
        box: BoxScore,
        score: RegulationScore,
    ) -> None: ...

    def final_game_ids(self, league: str) -> set[int]: ...

    def regulation_scores(self, league: str, game_ids: Iterable[int]) -> dict[int, tuple[int, int]]: ...

    def games_frame(self, league: str) -> pd.DataFrame: ...

    def goalie_games_frame(self, league: str) -> pd.DataFrame: ...

    def shots_frame(self, league: str) -> pd.DataFrame: ...

    def player_games_frame(self, league: str) -> pd.DataFrame: ...

    def goals_frame(self, league: str) -> pd.DataFrame: ...

    def save_predictions(self, league: str, rows: Iterable[StoredPrediction]) -> None: ...

    def official_predictions(self, league: str, game_ids: Iterable[int]) -> dict[int, StoredPrediction]: ...

    def all_official_predictions(self, league: str) -> list[StoredPrediction]: ...

    def player_names(self, league: str, ids: Iterable[int]) -> dict[int, str]: ...

    def teams(self, league: str) -> dict[int, tuple[str, str, str | None]]: ...

    def save_scorers(self, league: str, rows: Iterable[StoredScorer]) -> None: ...

    def official_scorers(self, league: str, game_ids: Iterable[int]) -> dict[int, list[StoredScorer]]: ...

    def save_replay(self, league: str, rows: Iterable[ReplayPrediction]) -> None: ...

    def replay_predictions(self, league: str, model_version: str) -> list[ReplayPrediction]: ...

    def player_directory(self, league: str) -> list[PlayerEntry]: ...

    def save_goalie_reports(self, league: str, rows: Iterable[GoalieReport]) -> None: ...

    def latest_goalie_reports(
        self, league: str, game_ids: Iterable[int], before: str
    ) -> dict[tuple[int, int], GoalieReport]: ...

    def save_lineup_reports(self, league: str, rows: Iterable[LineupReport]) -> None: ...

    def latest_lineups(self, league: str, before: str) -> dict[int, LineupReport]: ...
