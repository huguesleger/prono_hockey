from prono.features.regulation_score import regulation_score
from prono.ingest.nhl_parse import parse_boxscore, parse_play_by_play, parse_schedule
from prono.storage.sqlite_store import SqliteHistoryStore


def test_save_and_read_final_game(tmp_path, load_fixture) -> None:
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    games = parse_schedule(load_fixture("nhl/schedule_week.json"))
    store.save_schedule("NHL", games)
    game = next(g for g in games if g.id == 2026020582)
    pbp = parse_play_by_play(load_fixture("nhl/pbp_ot.json"))
    box = parse_boxscore(load_fixture("nhl/box_ot.json"))
    store.save_final_game("NHL", game, pbp, box, regulation_score(pbp.goals))
    store.save_final_game("NHL", game, pbp, box, regulation_score(pbp.goals))
    assert store.final_game_ids("NHL") == {2026020582}
    assert store.regulation_scores("NHL", [2026020582]) == {2026020582: (3, 3)}
    db = store.connection
    assert db.execute("SELECT COUNT(*) FROM games").fetchone()[0] == len(games)
    assert db.execute("SELECT COUNT(*) FROM goals").fetchone()[0] == 7
    assert db.execute("SELECT COUNT(*) FROM goalie_game_stats WHERE starter = 1").fetchone()[0] == 2
    assert db.execute("SELECT situation_code FROM goals WHERE extra_attacker = 1").fetchone()[0] == "0651"
    store.save_schedule("NHL", games)
    assert db.execute("SELECT home_goals_60 FROM games WHERE id = 2026020582").fetchone()[0] == 3


def test_migrations_are_idempotent(tmp_path) -> None:
    SqliteHistoryStore(tmp_path / "h.sqlite").close()
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    assert store.connection.execute("PRAGMA user_version").fetchone()[0] == 5
