from datetime import datetime

import pandas as pd

from prono.publish.schema import (
    SCORER_SELECTION,
    SCORERS_PER_GAME,
    GameCard,
    HitRate,
    Prediction,
    Result,
    Scorer,
    TeamRef,
)
from prono.storage.base import StoredPrediction, StoredScorer

LIVE_STATES = {"LIVE", "CRIT"}


def team_ref(teams: dict[int, tuple[str, str, str | None]], team_id: int) -> TeamRef:
    abbrev, name, logo = teams.get(team_id, ("?", "?", None))
    logo = logo.replace("_light.svg", "_dark.svg") if logo else logo
    return TeamRef(id=int(team_id), abbrev=abbrev, name=name, logo_url=logo)


def _outcome(home: int, away: int) -> str:
    return "1" if home > away else "2" if away > home else "N"


def _result(game: pd.Series, prediction: Prediction | None) -> Result | None:
    if pd.isna(game["home_goals_60"]):
        return None
    outcome = _outcome(int(game["home_goals_60"]), int(game["away_goals_60"]))
    return Result(
        home_60=int(game["home_goals_60"]),
        away_60=int(game["away_goals_60"]),
        home_final=int(game["home_goals_final"]),
        away_final=int(game["away_goals_final"]),
        end=game["last_period_type"] or "REG",
        outcome=outcome,
        pick_hit=None if prediction is None else prediction.pick == outcome,
        double_chance_hit=None
        if prediction is None or prediction.double_chance is None
        else outcome in prediction.double_chance,
    )


def _status(game: pd.Series, now: datetime) -> str:
    return (
        "final"
        if not pd.isna(game["home_goals_60"])
        else "live"
        if game["state"] in LIVE_STATES or game["start_time_utc"] <= pd.Timestamp(now)
        else "upcoming"
    )


def game_card(
    league: str,
    game: pd.Series,
    teams: dict[int, tuple[str, str, str | None]],
    prediction: Prediction | None,
    now: datetime,
    limited: bool,
    scorers: list[Scorer] | None = None,
) -> GameCard:
    return GameCard(
        id=int(game["id"]),
        league=league,
        start_time_utc=game["start_time_utc"].to_pydatetime(),
        status=_status(game, now),
        home=team_ref(teams, game["home_team_id"]),
        away=team_ref(teams, game["away_team_id"]),
        limited_data=limited,
        prediction=prediction,
        result=_result(game, prediction),
        scorers=scorers or [],
    )


def scorer_cards(stored: list[StoredScorer], names: dict[int, str], goals: dict[int, int] | None) -> list[Scorer]:
    ranked = sorted(stored, key=lambda s: s.probability, reverse=True)
    keep = [s for s in ranked if s.probability >= SCORER_SELECTION] or ranked[:SCORERS_PER_GAME]
    keep = keep if len(keep) >= SCORERS_PER_GAME else ranked[:SCORERS_PER_GAME]
    return [
        Scorer(
            player_id=s.player_id,
            name=names.get(s.player_id, str(s.player_id)),
            team_id=s.team_id,
            probability=s.probability,
            scored=None if goals is None else goals.get(s.player_id, 0) > 0,
        )
        for s in keep
    ]


def scorer_rate(cards: list[GameCard]) -> HitRate:
    picks = [s for c in cards for s in c.scorers if s.probability >= SCORER_SELECTION and s.scored is not None]
    hits = sum(bool(s.scored) for s in picks)
    return HitRate(
        matches=len(picks),
        pick_hit_rate=round(hits / len(picks), 4) if picks else None,
        double_chance_matches=0,
        double_chance_hit_rate=None,
    )


def parse_prediction(stored: StoredPrediction | None) -> Prediction | None:
    return None if stored is None else Prediction.model_validate_json(stored.payload)
