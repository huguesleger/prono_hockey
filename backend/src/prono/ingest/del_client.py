import time
from typing import Any

import httpx

from prono.ingest.raw_cache import RawCache

SITE = "https://s3.eu-west-1.amazonaws.com/de.hokejovyzapis.cz"
RETRY_STATUSES = {429, 500, 502, 503, 504}


class DelApiError(RuntimeError):
    pass


class DelClient:
    def __init__(
        self,
        cache: RawCache,
        transport: httpx.BaseTransport | None = None,
        min_interval: float = 0.35,
        max_attempts: int = 4,
        backoff: float = 2.0,
    ) -> None:
        self._cache = cache
        self._http = httpx.Client(
            base_url=SITE,
            timeout=30.0,
            transport=transport,
            headers={"User-Agent": "Mozilla/5.0 (prono-hockey, usage personnel)"},
        )
        self._min_interval = min_interval
        self._max_attempts = max_attempts
        self._backoff = backoff
        self._last_call = 0.0

    def close(self) -> None:
        self._http.close()

    def _get(self, path: str) -> Any:
        for attempt in range(1, self._max_attempts + 1):
            wait = self._last_call + self._min_interval - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            self._last_call = time.monotonic()
            try:
                response = self._http.get(path)
            except httpx.TransportError as error:
                if attempt == self._max_attempts:
                    raise DelApiError(f"{path}: {error}") from error
            else:
                if response.status_code == 200:
                    return response.json()
                if response.status_code not in RETRY_STATUSES or attempt == self._max_attempts:
                    raise DelApiError(f"{path}: HTTP {response.status_code}")
            time.sleep(self._backoff * 2 ** (attempt - 1))
        raise DelApiError(path)

    def _cached(self, key: str, path: str, finished: bool) -> Any:
        cached = self._cache.get(key) if finished else None
        if cached is not None:
            return cached
        body = self._get(path)
        if finished:
            self._cache.put(key, body)
        return body

    def schedule(self, bucket_year: int, league_id: int) -> dict:
        try:
            return self._get(f"/league-matches/{bucket_year}/{league_id}.json")
        except DelApiError as error:
            if "HTTP 404" in str(error) or "HTTP 403" in str(error):
                return {"matches": []}
            raise

    def events(self, game_id: int) -> dict:
        return self._cached(f"del/{game_id}/events", f"/matches/{game_id}/period-events.json", True)

    def roster(self, game_id: int) -> dict:
        return self._cached(f"del/{game_id}/roster", f"/matches/{game_id}/roster.json", True)

    def goalies(self, game_id: int) -> list:
        return self._cached(f"del/{game_id}/goalies", f"/matches/{game_id}/top-goalies.json", True)
