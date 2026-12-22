from datetime import datetime
from enum import StrEnum

from pydantic import BaseModel, ConfigDict


class Frozen(BaseModel):
    model_config = ConfigDict(frozen=True)


class Side(StrEnum):
    HOME = "home"
    AWAY = "away"


class Strength(StrEnum):
    EV = "EV"
    PP = "PP"
    SH = "SH"


class ShotKind(StrEnum):
    GOAL = "goal"
    ON_GOAL = "shot-on-goal"
    MISSED = "missed-shot"
    BLOCKED = "blocked-shot"


class Team(Frozen):
    id: int
    abbrev: str
    name: str
    logo_url: str | None


class GameInfo(Frozen):
    id: int
    season: int
    game_type: int
    start_time_utc: datetime
    home: Team
    away: Team
    neutral_site: bool
    state: str
    home_score: int | None
    away_score: int | None
    last_period_type: str | None

    @property
    def is_final(self) -> bool:
        return self.state in {"OFF", "FINAL"}


class Situation(Frozen):
    away_goalie: bool
    away_skaters: int
    home_skaters: int
    home_goalie: bool


class Player(Frozen):
    id: int
    team_id: int
    first_name: str
    last_name: str
    position: str


class ShotEvent(Frozen):
    event_id: int
    period: int
    period_type: str
    seconds_in_period: int
    kind: ShotKind
    side: Side
    team_id: int
    shooter_id: int | None
    goalie_id: int | None
    x: float | None
    y: float | None
    zone: str | None
    shot_type: str | None
    situation: Situation | None
    strength: Strength
    empty_net: bool
    extra_attacker: bool


class GoalEvent(Frozen):
    event_id: int
    period: int
    period_type: str
    seconds_in_period: int
    side: Side
    team_id: int
    scorer_id: int | None
    assist1_id: int | None
    assist2_id: int | None
    shot_type: str | None
    situation: Situation | None
    strength: Strength
    empty_net: bool
    extra_attacker: bool
    home_score_after: int | None
    away_score_after: int | None

    @property
    def is_regulation(self) -> bool:
        return self.period_type == "REG" and self.period <= 3


class PlayByPlay(Frozen):
    game_id: int
    home_team_id: int
    away_team_id: int
    last_period_type: str | None
    goals: tuple[GoalEvent, ...]
    shots: tuple[ShotEvent, ...]
    players: tuple[Player, ...]


class SkaterLine(Frozen):
    player_id: int
    team_id: int
    position: str
    goals: int
    assists: int
    shots: int
    pp_goals: int
    toi_seconds: int
    shifts: int


class GoalieLine(Frozen):
    player_id: int
    team_id: int
    starter: bool
    shots_against: int
    saves: int
    goals_against: int
    toi_seconds: int


class BoxScore(Frozen):
    game_id: int
    skaters: tuple[SkaterLine, ...]
    goalies: tuple[GoalieLine, ...]


class RegulationScore(Frozen):
    home_goals: int
    away_goals: int
    home_empty_net: int
    away_empty_net: int
    home_extra_attacker: int
    away_extra_attacker: int

    @property
    def outcome(self) -> str:
        return "1" if self.home_goals > self.away_goals else "2" if self.away_goals > self.home_goals else "N"
