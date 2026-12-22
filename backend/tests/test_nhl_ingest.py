from datetime import date

import httpx

from prono.ingest.nhl_client import NhlClient
from prono.ingest.nhl_ingest import ingest_seasons
from prono.ingest.nhl_parse import parse_schedule
from prono.ingest.raw_cache import RawCache
from prono.storage.sqlite_store import SqliteHistoryStore


def test_ingest_season_stores_final_games_and_reports_failures(tmp_path, load_fixture) -> None:
    week = load_fixture("nhl/schedule_week.json")
    responses = {
        "play-by-play": load_fixture("nhl/pbp_ot.json"),
        "boxscore": load_fixture("nhl/box_ot.json"),
    }

    def handler(request: httpx.Request) -> httpx.Response:
        path = request.url.path
        kind = path.rsplit("/", 1)[-1]
        return (
            httpx.Response(200, json=week)
            if "/schedule/" in path
            else httpx.Response(200, json=responses[kind])
            if "/2026020582/" in path
            else httpx.Response(404)
        )

    client = NhlClient(RawCache(tmp_path / "raw"), transport=httpx.MockTransport(handler), min_interval=0, backoff=0)
    store = SqliteHistoryStore(tmp_path / "h.sqlite")
    report = ingest_seasons(client, store, [20262027], until=date(2026, 12, 22), workers=2)
    assert report.stored == 1
    assert store.regulation_scores("NHL", [2026020582]) == {2026020582: (3, 3)}
    finished = sum(1 for g in parse_schedule(week) if g.is_final)
    assert len(report.anomalies) == finished - 1
    assert all("HTTP 404" in line for line in report.anomalies)
    rerun = ingest_seasons(client, store, [20262027], until=date(2026, 12, 22), workers=2)
    assert rerun.skipped_existing == 1
