import threading
import time
from datetime import date
from typing import Any

import httpx

from prono.ingest.raw_cache import RawCache

Json = dict[str, Any]

BASE_URL = "https://api-web.nhle.com/v1"
FINAL_STATES = {"OFF", "FINAL"}
RETRY_STATUSES = {429, 500, 502, 503, 504}


class NhlApiError(RuntimeError):
    pass


class NhlClient:
    def __init__(
        self,
        cache: RawCache,
        transport: httpx.BaseTransport | None = None,
        min_interval: float = 0.1,
        max_attempts: int = 5,
        backoff: float = 1.0,
    ) -> None:
        self._cache = cache
        self._http = httpx.Client(
            base_url=BASE_URL,
            timeout=30.0,
            transport=transport,
            headers={"User-Agent": "prono-hockey/0.1"},
            follow_redirects=True,
        )
        self._min_interval = min_interval
        self._max_attempts = max_attempts
        self._backoff = backoff
        self._lock = threading.Lock()
        self._last_call = 0.0

    def close(self) -> None:
        self._http.close()

    def _throttle(self) -> None:
        with self._lock:
            wait = self._last_call + self._min_interval - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            self._last_call = time.monotonic()

    def _fetch(self, path: str) -> Json:
        for attempt in range(1, self._max_attempts + 1):
            self._throttle()
            try:
                response = self._http.get(path)
            except httpx.TransportError as error:
                if attempt == self._max_attempts:
                    raise NhlApiError(f"{path}: {error}") from error
            else:
                if response.status_code == 200:
                    return response.json()
                if response.status_code not in RETRY_STATUSES or attempt == self._max_attempts:
                    raise NhlApiError(f"{path}: HTTP {response.status_code}")
            time.sleep(self._backoff * 2 ** (attempt - 1))
        raise NhlApiError(path)

    def _final_game_json(self, path: str) -> Json:
        cached = self._cache.get(path)
        if cached is not None:
            return cached
        fresh = self._fetch(path)
        if fresh.get("gameState") in FINAL_STATES:
            self._cache.put(path, fresh)
        return fresh

    def schedule(self, day: date) -> Json:
        return self._fetch(f"/schedule/{day.isoformat()}")

    def play_by_play(self, game_id: int) -> Json:
        return self._final_game_json(f"/gamecenter/{game_id}/play-by-play")

    def boxscore(self, game_id: int) -> Json:
        return self._final_game_json(f"/gamecenter/{game_id}/boxscore")

    def right_rail(self, game_id: int) -> Json:
        return self._fetch(f"/gamecenter/{game_id}/right-rail")
