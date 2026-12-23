from datetime import datetime
from typing import Literal

from pydantic import BaseModel

SCHEMA_VERSION = 1
DRIFT_MATCHES = 100
DRIFT_POINTS = 0.05
CALIBRATION_STEP = 0.1
HISTORY_DAYS = 30
SCORERS_PER_GAME = 5
SCORER_SELECTION = 0.4

League = Literal["NHL", "MAGNUS", "DEL"]
Pick = Literal["1", "2"]
DoubleChance = Literal["1N", "N2"]
Confidence = Literal["HIGH", "MEDIUM", "LOW"]
Status = Literal["upcoming", "live", "final"]
End = Literal["REG", "OT", "SO"]


class Probabilities(BaseModel):
    p1: float
    pn: float
    p2: float


class TeamRef(BaseModel):
    id: int
    abbrev: str
    name: str
    logo_url: str | None


class Score(BaseModel):
    home: int
    away: int
    probability: float


class ExpectedGoals(BaseModel):
    home: float
    away: float


class Opinions(BaseModel):
    poisson: Probabilities
    elo: Probabilities


class Goalie(BaseModel):
    id: int | None
    name: str | None
    confirmed: bool


class Goalies(BaseModel):
    home: Goalie
    away: Goalie


class Factors(BaseModel):
    home_rest_days: int
    away_rest_days: int
    home_back_to_back: bool
    away_back_to_back: bool
    neutral_site: bool


class Result(BaseModel):
    home_60: int
    away_60: int
    home_final: int
    away_final: int
    end: End
    outcome: Literal["1", "N", "2"]
    pick_hit: bool | None
    double_chance_hit: bool | None


class Scorer(BaseModel):
    player_id: int
    name: str
    team_id: int
    probability: float
    scored: bool | None


class ScoresByOutcome(BaseModel):
    home: Score
    draw: Score
    away: Score


class Prediction(BaseModel):
    probabilities: Probabilities
    pick: Pick
    double_chance: DoubleChance | None
    double_chance_safe: bool
    confidence: Confidence
    close_game: bool
    models_disagree: bool
    expected_goals: ExpectedGoals
    most_likely_score: Score
    top_scores: list[Score]
    scores_by_outcome: ScoresByOutcome | None = None
    opinions: Opinions
    goalies: Goalies
    factors: Factors
    model_version: str
    computed_at: datetime


class GameCard(BaseModel):
    id: int
    league: League
    start_time_utc: datetime
    status: Status
    home: TeamRef
    away: TeamRef
    limited_data: bool
    prediction: Prediction | None
    result: Result | None
    scorers: list[Scorer]


class UpcomingFile(BaseModel):
    schema_version: int = SCHEMA_VERSION
    generated_at: datetime
    games: list[GameCard]


class HitRate(BaseModel):
    matches: int
    pick_hit_rate: float | None
    double_chance_matches: int
    double_chance_hit_rate: float | None


class HistoryEntry(BaseModel):
    id: int
    start_time_utc: datetime
    home: TeamRef
    away: TeamRef
    probabilities: Probabilities
    pick: Pick
    double_chance: DoubleChance | None
    confidence: Confidence
    home_60: int
    away_60: int
    outcome: Literal["1", "N", "2"]
    pick_hit: bool
    double_chance_hit: bool | None
    replay: bool


class CalibrationBin(BaseModel):
    low: float
    high: float
    count: int
    announced: float
    observed: float


class Drift(BaseModel):
    matches: int
    announced: float | None
    observed: float | None
    alert: bool


class LeaguePerformance(BaseModel):
    league: League
    last_7_days: HitRate
    last_30_days: HitRate
    season: HitRate
    by_confidence: dict[Confidence, HitRate]
    scorer_selection: HitRate
    calibration: list[CalibrationBin]
    drift: Drift
    replayed_matches: int
    history: list[HistoryEntry]


class PerformanceFile(BaseModel):
    schema_version: int = SCHEMA_VERSION
    generated_at: datetime
    leagues: list[LeaguePerformance]
