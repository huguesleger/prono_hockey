import time
from datetime import date

import httpx

from prono.ingest.dfo_parse import AnnouncedGame, ProjectedLineup, page_props, projected_lineup, starting_goalies

SITE = "https://www.dailyfaceoff.com"
RETRY_STATUSES = {429, 500, 502, 503, 504}


class DfoError(RuntimeError):
    pass


class DfoClient:
    def __init__(
        self,
        transport: httpx.BaseTransport | None = None,
        min_interval: float = 1.0,
        max_attempts: int = 3,
        backoff: float = 2.0,
    ) -> None:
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

    def _page(self, path: str) -> str:
        for attempt in range(1, self._max_attempts + 1):
            wait = self._last_call + self._min_interval - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            self._last_call = time.monotonic()
            try:
                response = self._http.get(path)
            except httpx.TransportError as error:
                if attempt == self._max_attempts:
                    raise DfoError(f"{path}: {error}") from error
            else:
                if response.status_code == 200:
                    return response.text
                if response.status_code not in RETRY_STATUSES or attempt == self._max_attempts:
                    raise DfoError(f"{path}: HTTP {response.status_code}")
            time.sleep(self._backoff * attempt)
        raise DfoError(path)

    def starting_goalies(self, day: date) -> list[AnnouncedGame]:
        return starting_goalies(page_props(self._page(f"/starting-goalies/{day.isoformat()}")))

    def lineup(self, team_slug: str) -> ProjectedLineup:
        return projected_lineup(page_props(self._page(f"/teams/{team_slug}/line-combinations")))
