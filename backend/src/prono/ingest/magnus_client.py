import time
from typing import Any

import httpx

from prono.ingest.magnus_parse import extract_detail
from prono.ingest.raw_cache import RawCache

Json = dict[str, Any]

SITE = "https://liguemagnus.com"
AJAX = "/wp-admin/admin-ajax.php"
MAGNUS_TYPE = 1
RETRY_STATUSES = {429, 500, 502, 503, 504}


class MagnusApiError(RuntimeError):
    pass


class MagnusClient:
    def __init__(
        self,
        cache: RawCache,
        transport: httpx.BaseTransport | None = None,
        min_interval: float = 1.0,
        max_attempts: int = 4,
        backoff: float = 2.0,
    ) -> None:
        self._cache = cache
        self._http = httpx.Client(
            base_url=SITE,
            timeout=30.0,
            transport=transport,
            headers={"User-Agent": "Mozilla/5.0 (prono-hockey, usage personnel)"},
            follow_redirects=True,
        )
        self._min_interval = min_interval
        self._max_attempts = max_attempts
        self._backoff = backoff
        self._last_call = 0.0

    def close(self) -> None:
        self._http.close()

    def _get(self, path: str, params: dict[str, Any] | None = None) -> httpx.Response:
        for attempt in range(1, self._max_attempts + 1):
            wait = self._last_call + self._min_interval - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            self._last_call = time.monotonic()
            try:
                response = self._http.get(path, params=params)
            except httpx.TransportError as error:
                if attempt == self._max_attempts:
                    raise MagnusApiError(f"{path}: {error}") from error
            else:
                if response.status_code == 200:
                    return response
                if response.status_code not in RETRY_STATUSES or attempt == self._max_attempts:
                    raise MagnusApiError(f"{path}: HTTP {response.status_code}")
            time.sleep(self._backoff * 2 ** (attempt - 1))
        raise MagnusApiError(path)

    def _ajax(self, action: str, **params: Any) -> Json:
        body = self._get(AJAX, {"action": action, **params}).json()
        if not body.get("success", False):
            raise MagnusApiError(f"{action}: réponse en échec")
        return body

    def competitions(self) -> list[Json]:
        return self._ajax("get_competition_by_type", id_type=MAGNUS_TYPE)["data"]["data"]

    def phases(self, competition_id: int) -> list[Json]:
        return self._ajax("get_phases", competition_id=competition_id)["data"]["data"]

    def games(self, phase_id: int) -> Json:
        return self._ajax("get_rencontres", phase_id=phase_id, par_page=700)

    def detail(self, game_id: int, finished: bool) -> Json:
        key = f"rencontre/{game_id}"
        cached = self._cache.get(key) if finished else None
        if cached is not None:
            return cached
        detail = extract_detail(self._get(f"/rencontre/{game_id}/").text)
        if finished and detail.get("est_terminee"):
            self._cache.put(key, detail)
        return detail
