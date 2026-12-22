CREATE TABLE goalie_reports (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    fetched_at TEXT NOT NULL,
    goalie_id INTEGER,
    goalie_name TEXT NOT NULL,
    status TEXT NOT NULL,
    PRIMARY KEY (league, game_id, team_id, fetched_at)
);
CREATE TABLE lineup_reports (
    league TEXT NOT NULL,
    team_id INTEGER NOT NULL,
    fetched_at TEXT NOT NULL,
    source_updated_at TEXT,
    dressed TEXT NOT NULL,
    injured TEXT NOT NULL,
    unmatched TEXT NOT NULL,
    PRIMARY KEY (league, team_id, fetched_at)
);
