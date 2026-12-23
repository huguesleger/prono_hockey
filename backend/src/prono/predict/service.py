from datetime import UTC, datetime

import numpy as np
import pandas as pd

from prono.backtest.walk_forward import LeagueConfig, ModelParams
from prono.config import DEL, MAGNUS
from prono.decision.rules import decide
from prono.models.elo import elo_pregame, fit_ordered_logit
from prono.models.frame import build_frame, game_day
from prono.models.poisson import (
    best_score_by_outcome,
    fit_poisson,
    outcome_probabilities,
    predict_lambdas,
    score_matrix,
)
from prono.publish.schema import (
    ExpectedGoals,
    Factors,
    Goalie,
    Goalies,
    Opinions,
    Prediction,
    Probabilities,
    Score,
    ScoresByOutcome,
)
from prono.storage.base import GoalieReport, HistoryStore, StoredPrediction

TOP_SCORES = 6
HORIZON = pd.Timedelta(days=3)


def _probabilities(p: np.ndarray) -> Probabilities:
    return Probabilities(p1=round(float(p[0]), 4), pn=round(float(p[1]), 4), p2=round(float(p[2]), 4))


def _scores_by_outcome(matrix: np.ndarray) -> ScoresByOutcome:
    home, draw, away = (Score(home=h, away=a, probability=round(p, 4)) for h, a, p in best_score_by_outcome(matrix))
    return ScoresByOutcome(home=home, draw=draw, away=away)


def _top_scores(matrix: np.ndarray) -> list[Score]:
    order = np.argsort(matrix, axis=None)[::-1][:TOP_SCORES]
    return [
        Score(home=int(h), away=int(a), probability=round(float(matrix[h, a]), 4))
        for h, a in (np.unravel_index(i, matrix.shape) for i in order)
    ]


TRUSTED_STATUSES = {"Confirmed", "Likely"}
CONFIRMED = "Confirmed"


def _goalie(starter: float, names: dict[int, str], confirmed: bool) -> Goalie:
    return (
        Goalie(id=None, name=None, confirmed=False)
        if np.isnan(starter)
        else Goalie(id=int(starter), name=names.get(int(starter)), confirmed=confirmed)
    )


def trusted_starters(reports: dict[tuple[int, int], GoalieReport]) -> dict[tuple[int, int], int]:
    return {
        key: report.goalie_id
        for key, report in reports.items()
        if report.goalie_id is not None and report.status in TRUSTED_STATUSES
    }


def confirmed_starters(reports: dict[tuple[int, int], GoalieReport]) -> set[tuple[int, int]]:
    return {key for key, report in reports.items() if report.goalie_id is not None and report.status == CONFIRMED}


def predict_upcoming(
    store: HistoryStore,
    league: LeagueConfig,
    params: ModelParams,
    model_version: str,
    now: datetime,
    horizon: pd.Timedelta = HORIZON,
) -> list[tuple[int, Prediction]]:
    games = store.games_frame(league.code)
    window = games[
        games["home_goals_60"].isna()
        & (games["start_time_utc"] > pd.Timestamp(now))
        & (games["start_time_utc"] <= pd.Timestamp(now) + horizon)
    ]
    reports = store.latest_goalie_reports(league.code, window["id"], now.isoformat())
    confirmed = confirmed_starters(reports)
    frame = build_frame(
        games,
        store.goalie_games_frame(league.code),
        store.shots_frame(league.code),
        set(league.train_seasons),
        use_xg=league.use_xg,
        include_upcoming=True,
        announced=trusted_starters(reports),
    )
    frame = frame.assign(elo_diff=elo_pregame(frame, params.elo))
    now_ts = pd.Timestamp(now)
    target = frame[
        (frame["is_upcoming"] == 1) & (frame["start_time_utc"] > now_ts) & (frame["start_time_utc"] <= now_ts + horizon)
    ]
    if target.empty:
        return []
    played = frame[frame["is_upcoming"] == 0]
    as_of = game_day(pd.Series([now_ts])).iloc[0]
    season = int(target["season"].max())
    fit = fit_poisson(played, as_of, season, params.poisson)
    recent = played[played["day"] >= as_of - pd.Timedelta(days=params.elo_window_days)]
    logit = fit_ordered_logit(recent["elo_diff"].to_numpy(), recent["outcome"].to_numpy().astype(int))
    lam_home, lam_away = predict_lambdas(fit, target)
    rho, inflation = params.poisson.rho, params.poisson.draw_inflation
    poisson = outcome_probabilities(lam_home, lam_away, rho, inflation)
    elo = logit.predict(target["elo_diff"].to_numpy())
    final = params.ensemble_weight * poisson + (1 - params.ensemble_weight) * elo
    names = store.player_names(
        league.code, [int(g) for g in pd.concat([target["home_starter"], target["away_starter"]]).dropna()]
    )
    computed_at = datetime.now(UTC).replace(microsecond=0)
    out = []
    for i, game in enumerate(target.itertuples()):
        favorite = 0 if final[i, 0] >= final[i, 2] else 2
        disagree = abs(poisson[i, favorite] - elo[i, favorite]) > 0.10
        decision = decide(*final[i], models_disagree=disagree)
        matrix = score_matrix(lam_home[i], lam_away[i], rho, inflation)
        top = _top_scores(matrix)
        out.append(
            (
                int(game.id),
                Prediction(
                    probabilities=_probabilities(final[i]),
                    pick=decision.pick,
                    double_chance=decision.double_chance,
                    double_chance_safe=decision.double_chance_safe,
                    confidence=decision.confidence.name,
                    close_game=decision.close_game,
                    models_disagree=bool(disagree),
                    expected_goals=ExpectedGoals(home=round(float(lam_home[i]), 2), away=round(float(lam_away[i]), 2)),
                    most_likely_score=top[0],
                    top_scores=top,
                    scores_by_outcome=_scores_by_outcome(matrix),
                    opinions=Opinions(poisson=_probabilities(poisson[i]), elo=_probabilities(elo[i])),
                    goalies=Goalies(
                        home=_goalie(game.home_starter, names, (game.id, game.home_team_id) in confirmed),
                        away=_goalie(game.away_starter, names, (game.id, game.away_team_id) in confirmed),
                    ),
                    factors=Factors(
                        home_rest_days=int(game.home_rest),
                        away_rest_days=int(game.away_rest),
                        home_back_to_back=bool(game.home_rest <= 1),
                        away_back_to_back=bool(game.away_rest <= 1),
                        neutral_site=bool(game.neutral_site),
                    ),
                    model_version=model_version,
                    computed_at=computed_at,
                ),
            )
        )
    return out


def stored(game_id: int, start: pd.Timestamp, prediction: Prediction) -> StoredPrediction:
    return StoredPrediction(
        game_id=game_id,
        model_version=prediction.model_version,
        computed_at=prediction.computed_at.astimezone(UTC).isoformat(),
        start_time_utc=start.tz_convert("UTC").isoformat(),
        p1=prediction.probabilities.p1,
        pn=prediction.probabilities.pn,
        p2=prediction.probabilities.p2,
        pick=prediction.pick,
        double_chance=prediction.double_chance,
        confidence=prediction.confidence,
        payload=prediction.model_dump_json(),
    )


def is_limited(league: str) -> bool:
    return league in {MAGNUS, DEL}
