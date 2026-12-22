CREATE TABLE scorer_predictions (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    computed_at TEXT NOT NULL,
    start_time_utc TEXT NOT NULL,
    model_version TEXT NOT NULL,
    team_id INTEGER NOT NULL,
    probability REAL NOT NULL,
    PRIMARY KEY (league, game_id, player_id, computed_at)
);
CREATE INDEX scorer_predictions_by_game ON scorer_predictions (league, game_id, computed_at);
