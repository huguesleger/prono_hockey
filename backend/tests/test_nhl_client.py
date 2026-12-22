import httpx
import pytest

from prono.ingest.nhl_client import NhlApiError, NhlClient
from prono.ingest.raw_cache import RawCache


def _client(tmp_path, handler) -> NhlClient:
    return NhlClient(RawCache(tmp_path), transport=httpx.MockTransport(handler), min_interval=0, backoff=0)


def test_retries_then_succeeds(tmp_path) -> None:
    calls = []

    def handler(request: httpx.Request) -> httpx.Response:
        calls.append(request.url.path)
        return httpx.Response(503) if len(calls) < 3 else httpx.Response(200, json={"gameState": "OFF", "id": 1})

    assert _client(tmp_path, handler).play_by_play(1)["id"] == 1
    assert len(calls) == 3


def test_final_games_are_cached(tmp_path) -> None:
    calls = []

    def handler(request: httpx.Request) -> httpx.Response:
        calls.append(1)
        return httpx.Response(200, json={"gameState": "OFF", "id": 7})

    client = _client(tmp_path, handler)
    client.boxscore(7)
    client.boxscore(7)
    assert len(calls) == 1


def test_live_games_are_not_cached(tmp_path) -> None:
    calls = []

    def handler(request: httpx.Request) -> httpx.Response:
        calls.append(1)
        return httpx.Response(200, json={"gameState": "LIVE", "id": 7})

    client = _client(tmp_path, handler)
    client.boxscore(7)
    client.boxscore(7)
    assert len(calls) == 2


def test_client_error_is_not_retried(tmp_path) -> None:
    calls = []

    def handler(request: httpx.Request) -> httpx.Response:
        calls.append(1)
        return httpx.Response(404)

    with pytest.raises(NhlApiError):
        _client(tmp_path, handler).play_by_play(1)
    assert len(calls) == 1
