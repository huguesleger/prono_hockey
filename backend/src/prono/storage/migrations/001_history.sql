CREATE TABLE teams (
    league TEXT NOT NULL,
    id INTEGER NOT NULL,
    abbrev TEXT NOT NULL,
    name TEXT NOT NULL,
    logo_url TEXT,
    PRIMARY KEY (league, id)
);

CREATE TABLE players (
    league TEXT NOT NULL,
    id INTEGER NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    position TEXT NOT NULL,
    last_team_id INTEGER,
    PRIMARY KEY (league, id)
);

CREATE TABLE games (
    league TEXT NOT NULL,
    id INTEGER NOT NULL,
    season INTEGER NOT NULL,
    game_type INTEGER NOT NULL,
    start_time_utc TEXT NOT NULL,
    home_team_id INTEGER NOT NULL,
    away_team_id INTEGER NOT NULL,
    neutral_site INTEGER NOT NULL,
    state TEXT NOT NULL,
    home_goals_60 INTEGER,
    away_goals_60 INTEGER,
    home_goals_final INTEGER,
    away_goals_final INTEGER,
    last_period_type TEXT,
    home_empty_net_60 INTEGER,
    away_empty_net_60 INTEGER,
    home_extra_attacker_60 INTEGER,
    away_extra_attacker_60 INTEGER,
    ingested_at TEXT NOT NULL,
    PRIMARY KEY (league, id)
);
CREATE INDEX games_by_time ON games (league, start_time_utc);
CREATE INDEX games_by_season ON games (league, season);

CREATE TABLE goals (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    event_id INTEGER NOT NULL,
    period INTEGER NOT NULL,
    period_type TEXT NOT NULL,
    seconds_in_period INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    is_home INTEGER NOT NULL,
    scorer_id INTEGER,
    assist1_id INTEGER,
    assist2_id INTEGER,
    shot_type TEXT,
    situation_code TEXT,
    strength TEXT NOT NULL,
    empty_net INTEGER NOT NULL,
    extra_attacker INTEGER NOT NULL,
    PRIMARY KEY (league, game_id, event_id)
);
CREATE INDEX goals_by_scorer ON goals (league, scorer_id);

CREATE TABLE shots (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    event_id INTEGER NOT NULL,
    period INTEGER NOT NULL,
    period_type TEXT NOT NULL,
    seconds_in_period INTEGER NOT NULL,
    kind TEXT NOT NULL,
    team_id INTEGER NOT NULL,
    is_home INTEGER NOT NULL,
    shooter_id INTEGER,
    goalie_id INTEGER,
    x REAL,
    y REAL,
    zone TEXT,
    shot_type TEXT,
    situation_code TEXT,
    strength TEXT NOT NULL,
    empty_net INTEGER NOT NULL,
    extra_attacker INTEGER NOT NULL,
    PRIMARY KEY (league, game_id, event_id)
);
CREATE INDEX shots_by_shooter ON shots (league, shooter_id);

CREATE TABLE player_game_stats (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    position TEXT NOT NULL,
    goals INTEGER NOT NULL,
    assists INTEGER NOT NULL,
    shots INTEGER NOT NULL,
    pp_goals INTEGER NOT NULL,
    toi_seconds INTEGER NOT NULL,
    shifts INTEGER NOT NULL,
    PRIMARY KEY (league, game_id, player_id)
);
CREATE INDEX player_game_stats_by_player ON player_game_stats (league, player_id);

CREATE TABLE goalie_game_stats (
    league TEXT NOT NULL,
    game_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    starter INTEGER NOT NULL,
    shots_against INTEGER NOT NULL,
    saves INTEGER NOT NULL,
    goals_against INTEGER NOT NULL,
    toi_seconds INTEGER NOT NULL,
    PRIMARY KEY (league, game_id, player_id)
);
CREATE INDEX goalie_game_stats_by_player ON goalie_game_stats (league, player_id);
