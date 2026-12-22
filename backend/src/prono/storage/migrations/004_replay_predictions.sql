CREATE TABLE replay_predictions (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    model_version TEXT NOT NULL,
    p1 REAL NOT NULL,
    pn REAL NOT NULL,
    p2 REAL NOT NULL,
    models_disagree INTEGER NOT NULL,
    PRIMARY KEY (league, game_id, model_version)
);
