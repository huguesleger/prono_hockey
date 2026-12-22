CREATE TABLE predictions (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    model_version TEXT NOT NULL,
    computed_at TEXT NOT NULL,
    start_time_utc TEXT NOT NULL,
    p1 REAL NOT NULL,
    pn REAL NOT NULL,
    p2 REAL NOT NULL,
    pick TEXT NOT NULL,
    double_chance TEXT,
    confidence TEXT NOT NULL,
    payload TEXT NOT NULL,
    PRIMARY KEY (league, game_id, computed_at)
);
CREATE INDEX predictions_by_game ON predictions (league, game_id, computed_at);
