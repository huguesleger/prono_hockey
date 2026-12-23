import json
from datetime import UTC, datetime, timedelta

import numpy as np
import pandas as pd

from prono.models.frame import probable_starters
from prono.predict.service import is_limited
from prono.publish.builder import game_card, scorer_rate, team_ref
from prono.publish.performance import calibration, drift, live_entries, performance, replay_entries
from prono.publish.schema import (
    ExpectedGoals,
    Factors,
    Goalie,
    Goalies,
    Opinions,
    PerformanceFile,
    Prediction,
    Probabilities,
    Score,
    ScoresByOutcome,
    UpcomingFile,
)
from prono.storage.base import ReplayPrediction, StoredPrediction
from prono.storage.sqlite_store import SqliteHistoryStore

NOW = datetime(2026, 12, 21, 12, tzinfo=UTC)
P = Probabilities(p1=0.55, pn=0.2, p2=0.25)


def _prediction(pick: str = "1", double_chance: str | None = None, at: datetime = NOW) -> Prediction:
    score = Score(home=3, away=2, probability=0.06)
    goalie = Goalie(id=1, name="Gardien", confirmed=False)
    return Prediction(
        probabilities=P,
        pick=pick,
        double_chance=double_chance,
        double_chance_safe=False,
        confidence="HIGH",
        close_game=False,
        models_disagree=False,
        expected_goals=ExpectedGoals(home=3.2, away=2.5),
        most_likely_score=score,
        top_scores=[score],
        scores_by_outcome=ScoresByOutcome(
            home=score, draw=Score(home=2, away=2, probability=0.07), away=Score(home=2, away=3, probability=0.04)
        ),
        opinions=Opinions(poisson=P, elo=P),
        goalies=Goalies(home=goalie, away=goalie),
        factors=Factors(
            home_rest_days=2, away_rest_days=1, home_back_to_back=False, away_back_to_back=True, neutral_site=False
        ),
        model_version="nhl-v1",
        computed_at=at,
    )


def _game(gid: int, start: datetime, home60: float | None, away60: float | None) -> pd.Series:
    return pd.Series(
        {
            "id": gid,
            "start_time_utc": pd.Timestamp(start),
            "state": "OFF" if home60 is not None else "FUT",
            "home_team_id": 1,
            "away_team_id": 2,
            "home_goals_60": np.nan if home60 is None else home60,
            "away_goals_60": np.nan if away60 is None else away60,
            "home_goals_final": np.nan if home60 is None else home60 + 1,
            "away_goals_final": np.nan if away60 is None else away60,
            "last_period_type": "OT" if home60 is not None else None,
        }
    )


TEAMS = {
    1: ("TBL", "Tampa Bay Lightning", "https://assets.nhle.com/logos/nhl/svg/TBL_light.svg"),
    2: ("STL", "St. Louis", None),
}


def test_upcoming_card_round_trips_through_the_json_contract() -> None:
    card = game_card("NHL", _game(1, NOW + timedelta(hours=8), None, None), TEAMS, _prediction(), NOW, False)
    payload = json.loads(UpcomingFile(generated_at=NOW, games=[card]).model_dump_json())
    assert payload["schema_version"] == 1
    game = payload["games"][0]
    assert game["status"] == "upcoming"
    assert game["result"] is None
    assert game["home"]["logo_url"].endswith("_dark.svg")
    assert game["away"]["logo_url"] is None
    assert set(game["prediction"]) >= {"probabilities", "pick", "double_chance", "confidence", "goalies", "factors"}
    assert UpcomingFile.model_validate(payload).games[0] == card


def test_result_is_judged_on_the_60_minute_score() -> None:
    tied_after_60 = _game(2, NOW - timedelta(hours=5), 2, 2)
    card = game_card("NHL", tied_after_60, TEAMS, _prediction("1", "1N"), NOW, False)
    assert card.status == "final"
    assert card.result.outcome == "N"
    assert card.result.end == "OT"
    assert card.result.home_final == 3
    assert card.result.pick_hit is False
    assert card.result.double_chance_hit is True


def test_performance_rates() -> None:
    cards = [
        game_card("NHL", _game(i, NOW - timedelta(days=d), h, a), TEAMS, _prediction("1", "1N"), NOW, False)
        for i, (d, h, a) in enumerate([(1, 3, 1), (2, 1, 1), (3, 0, 2), (20, 4, 0)])
    ]
    perf = performance("NHL", live_entries(cards), scorer_rate(cards), NOW, NOW - timedelta(days=60))
    assert perf.last_7_days.matches == 3
    assert perf.last_7_days.pick_hit_rate == round(1 / 3, 4)
    assert perf.last_7_days.double_chance_hit_rate == round(2 / 3, 4)
    assert perf.last_30_days.matches == 4
    assert perf.by_confidence["HIGH"].matches == 4
    assert perf.by_confidence["LOW"].pick_hit_rate is None
    assert [c.id for c in perf.history] == [0, 1, 2, 3]
    assert perf.replayed_matches == 0
    assert perf.drift.alert is False
    assert perf.drift.announced is None
    payload = json.loads(PerformanceFile(generated_at=NOW, leagues=[perf]).model_dump_json())
    assert PerformanceFile.model_validate(payload).leagues[0] == perf


def _games_frame() -> pd.DataFrame:
    return pd.DataFrame(
        [_game(10, NOW - timedelta(days=2), 1, 3), _game(11, NOW - timedelta(days=1), 2, 2), _game(12, NOW, None, None)]
    )


def test_replay_is_judged_with_the_decision_rules_and_live_wins() -> None:
    team = {tid: team_ref(TEAMS, tid) for tid in TEAMS}
    replays = [
        ReplayPrediction(game_id=gid, model_version="nhl-v1", p1=0.3, pn=0.2, p2=0.5, models_disagree=False)
        for gid in (10, 11, 12, 99)
    ]
    entries = replay_entries(replays, _games_frame(), team, skip={11})
    assert [e.id for e in entries] == [10]
    assert entries[0].pick == "2"
    assert entries[0].confidence == "HIGH"
    assert entries[0].pick_hit is True
    assert entries[0].replay is True
    assert entries[0].home.abbrev == "TBL"


def test_calibration_compares_announced_and_observed_per_bin() -> None:
    team = {tid: team_ref(TEAMS, tid) for tid in TEAMS}
    replays = [ReplayPrediction(game_id=10, model_version="v", p1=0.3, pn=0.2, p2=0.5, models_disagree=False)]
    bins = calibration(replay_entries(replays, _games_frame(), team, set()))
    assert [(b.low, b.count, b.observed) for b in bins] == [(0.2, 1, 0.0), (0.3, 1, 0.0), (0.5, 1, 1.0)]


def test_drift_alerts_only_on_a_large_and_significant_gap() -> None:
    def entries(hits: int) -> list:
        cards = [
            game_card(
                "NHL",
                _game(i, NOW - timedelta(hours=i), 3 if i < hits else 0, 1),
                TEAMS,
                _prediction("1"),
                NOW,
                False,
            )
            for i in range(100)
        ]
        return live_entries(cards)

    assert drift(entries(55)).alert is False
    assert drift(entries(40)).alert is True
    assert drift(entries(40)).announced == 0.55
    assert drift(entries(40)[:99]).alert is False


def _stored(gid: int, computed: datetime, start: datetime, p1: float) -> StoredPrediction:
    return StoredPrediction(
        game_id=gid,
        model_version="nhl-v1",
        computed_at=computed.isoformat(),
        start_time_utc=start.isoformat(),
        p1=p1,
        pn=0.2,
        p2=0.8 - p1,
        pick="1",
        double_chance=None,
        confidence="HIGH",
        payload="{}",
    )


def test_official_prediction_is_the_last_one_before_kick_off(tmp_path) -> None:
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    start = NOW + timedelta(hours=10)
    store.save_predictions(
        "NHL",
        [
            _stored(7, NOW, start, 0.50),
            _stored(7, NOW + timedelta(hours=6), start, 0.55),
            _stored(7, start + timedelta(minutes=5), start, 0.90),
        ],
    )
    store.save_predictions("NHL", [_stored(7, NOW, start, 0.10)])
    official = store.official_predictions("NHL", [7])
    assert official[7].p1 == 0.55
    rows = store.connection.execute("SELECT COUNT(*) FROM predictions").fetchone()[0]
    assert rows == 3


def _frame(rows: list[tuple]) -> pd.DataFrame:
    frame = pd.DataFrame(rows, columns=["id", "day", "home_team_id", "away_team_id", "home_starter", "away_starter"])
    frame["day"] = pd.to_datetime(frame["day"])
    frame["is_upcoming"] = frame["home_starter"].isna().astype(int)
    return frame


def test_probable_starter_uses_only_past_starts() -> None:
    frame = _frame(
        [
            (1, "2026-12-10", 1, 2, 30.0, 40.0),
            (2, "2026-12-12", 1, 3, 30.0, 50.0),
            (3, "2026-12-14", 1, 2, 31.0, 40.0),
            (4, "2026-12-16", 1, 2, np.nan, np.nan),
            (5, "2026-12-20", 2, 1, 41.0, 39.0),
        ]
    )
    filled = probable_starters(frame).set_index("id")
    assert filled.at[4, "home_starter"] == 30.0
    assert filled.at[4, "away_starter"] == 40.0


def test_probable_starter_rests_the_goalie_on_a_back_to_back() -> None:
    frame = _frame(
        [
            (1, "2026-12-10", 1, 2, 30.0, 40.0),
            (2, "2026-12-12", 1, 3, 30.0, 50.0),
            (3, "2026-12-13", 1, 2, 31.0, 40.0),
            (4, "2026-12-15", 1, 2, 30.0, 40.0),
            (5, "2026-12-16", 1, 2, np.nan, np.nan),
        ]
    )
    filled = probable_starters(frame).set_index("id")
    assert filled.at[5, "home_starter"] == 31.0


def test_a_game_without_prediction_is_not_judged() -> None:
    card = game_card("NHL", _game(3, NOW - timedelta(hours=5), 4, 1), TEAMS, None, NOW, False)
    assert card.result.outcome == "1"
    assert card.result.pick_hit is None
    assert card.result.double_chance_hit is None


def test_a_prediction_stored_before_scores_by_outcome_still_loads() -> None:
    old = _prediction().model_dump(mode="json")
    old.pop("scores_by_outcome")
    assert Prediction.model_validate(old).scores_by_outcome is None


def test_a_del_card_is_published_with_limited_data() -> None:
    card = game_card(
        "DEL", _game(1, NOW + timedelta(hours=8), None, None), TEAMS, _prediction(), NOW, is_limited("DEL")
    )
    payload = json.loads(UpcomingFile(generated_at=NOW, games=[card]).model_dump_json())
    assert payload["games"][0]["league"] == "DEL"
    assert payload["games"][0]["limited_data"] is True
    assert UpcomingFile.model_validate(payload).games[0] == card
