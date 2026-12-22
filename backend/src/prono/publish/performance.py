from collections.abc import Iterable
from datetime import datetime, timedelta
from math import sqrt

import pandas as pd

from prono.decision.rules import decide
from prono.publish.schema import (
    CALIBRATION_STEP,
    DRIFT_MATCHES,
    DRIFT_POINTS,
    HISTORY_DAYS,
    CalibrationBin,
    Drift,
    GameCard,
    HistoryEntry,
    HitRate,
    LeaguePerformance,
    Probabilities,
    TeamRef,
)
from prono.storage.base import ReplayPrediction

CONFIDENCE_LEVELS = ("HIGH", "MEDIUM", "LOW")
DRIFT_SIGMAS = 2.0


def _outcome(home: int, away: int) -> str:
    return "1" if home > away else "2" if away > home else "N"


def live_entries(cards: Iterable[GameCard]) -> list[HistoryEntry]:
    return [
        HistoryEntry(
            id=c.id,
            start_time_utc=c.start_time_utc,
            home=c.home,
            away=c.away,
            probabilities=c.prediction.probabilities,
            pick=c.prediction.pick,
            double_chance=c.prediction.double_chance,
            confidence=c.prediction.confidence,
            home_60=c.result.home_60,
            away_60=c.result.away_60,
            outcome=c.result.outcome,
            pick_hit=bool(c.result.pick_hit),
            double_chance_hit=c.result.double_chance_hit,
            replay=False,
        )
        for c in cards
        if c.prediction is not None and c.result is not None and c.result.pick_hit is not None
    ]


def replay_entries(
    replays: Iterable[ReplayPrediction],
    games: pd.DataFrame,
    team: dict[int, TeamRef],
    skip: set[int],
) -> list[HistoryEntry]:
    indexed = games.set_index("id", drop=False)
    entries = []
    for r in replays:
        if r.game_id in skip or r.game_id not in indexed.index:
            continue
        game = indexed.loc[r.game_id]
        if pd.isna(game["home_goals_60"]):
            continue
        decision = decide(r.p1, r.pn, r.p2, r.models_disagree)
        home, away = int(game["home_goals_60"]), int(game["away_goals_60"])
        outcome = _outcome(home, away)
        entries.append(
            HistoryEntry(
                id=r.game_id,
                start_time_utc=game["start_time_utc"].to_pydatetime(),
                home=team[int(game["home_team_id"])],
                away=team[int(game["away_team_id"])],
                probabilities=Probabilities(p1=round(r.p1, 4), pn=round(r.pn, 4), p2=round(r.p2, 4)),
                pick=decision.pick,
                double_chance=decision.double_chance,
                confidence=decision.confidence.name,
                home_60=home,
                away_60=away,
                outcome=outcome,
                pick_hit=decision.pick == outcome,
                double_chance_hit=None if decision.double_chance is None else outcome in decision.double_chance,
                replay=True,
            )
        )
    return entries


def hit_rate(entries: list[HistoryEntry]) -> HitRate:
    doubles = [e for e in entries if e.double_chance_hit is not None]
    return HitRate(
        matches=len(entries),
        pick_hit_rate=round(sum(e.pick_hit for e in entries) / len(entries), 4) if entries else None,
        double_chance_matches=len(doubles),
        double_chance_hit_rate=round(sum(bool(e.double_chance_hit) for e in doubles) / len(doubles), 4)
        if doubles
        else None,
    )


def _pick_probability(entry: HistoryEntry) -> float:
    return {"1": entry.probabilities.p1, "N": entry.probabilities.pn, "2": entry.probabilities.p2}[entry.pick]


def calibration(entries: list[HistoryEntry]) -> list[CalibrationBin]:
    points = [
        (p, entry.outcome == outcome)
        for entry in entries
        for outcome, p in (("1", entry.probabilities.p1), ("N", entry.probabilities.pn), ("2", entry.probabilities.p2))
    ]
    bins = int(round(1 / CALIBRATION_STEP))
    grouped: dict[int, list[tuple[float, bool]]] = {}
    for p, happened in points:
        grouped.setdefault(min(int(round(p / CALIBRATION_STEP, 9)), bins - 1), []).append((p, happened))
    return [
        CalibrationBin(
            low=round(i * CALIBRATION_STEP, 2),
            high=round((i + 1) * CALIBRATION_STEP, 2),
            count=len(rows),
            announced=round(sum(p for p, _ in rows) / len(rows), 4),
            observed=round(sum(h for _, h in rows) / len(rows), 4),
        )
        for i, rows in sorted(grouped.items())
    ]


def drift(entries: list[HistoryEntry]) -> Drift:
    recent = sorted(entries, key=lambda e: e.start_time_utc)[-DRIFT_MATCHES:]
    if len(recent) < DRIFT_MATCHES:
        return Drift(matches=len(recent), announced=None, observed=None, alert=False)
    probabilities = [_pick_probability(e) for e in recent]
    announced = sum(probabilities) / len(recent)
    observed = sum(e.pick_hit for e in recent) / len(recent)
    noise = sqrt(sum(p * (1 - p) for p in probabilities)) / len(recent)
    gap = abs(observed - announced)
    return Drift(
        matches=len(recent),
        announced=round(announced, 4),
        observed=round(observed, 4),
        alert=gap > DRIFT_POINTS and gap > DRIFT_SIGMAS * noise,
    )


def performance(
    league: str,
    entries: list[HistoryEntry],
    scorer_selection: HitRate,
    now: datetime,
    season_start: datetime,
) -> LeaguePerformance:
    def since(start: datetime) -> list[HistoryEntry]:
        return [e for e in entries if e.start_time_utc >= start]

    season = since(season_start)
    return LeaguePerformance(
        league=league,
        last_7_days=hit_rate(since(now - timedelta(days=7))),
        last_30_days=hit_rate(since(now - timedelta(days=30))),
        season=hit_rate(season),
        by_confidence={level: hit_rate([e for e in season if e.confidence == level]) for level in CONFIDENCE_LEVELS},
        scorer_selection=scorer_selection,
        calibration=calibration(season),
        drift=drift(season),
        replayed_matches=sum(e.replay for e in season),
        history=sorted(since(now - timedelta(days=HISTORY_DAYS)), key=lambda e: e.start_time_utc, reverse=True),
    )
