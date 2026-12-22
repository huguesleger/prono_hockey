import argparse
import logging
from datetime import UTC, date, datetime

from prono.config import HISTORY_DB, RAW_CACHE_DIR
from prono.ingest.nhl_client import NhlClient
from prono.ingest.nhl_ingest import ingest_seasons
from prono.ingest.raw_cache import RawCache
from prono.storage.sqlite_store import SqliteHistoryStore


def current_season(today: date) -> int:
    start = today.year if today.month >= 9 else today.year - 1
    return start * 10000 + start + 1


def default_seasons(today: date, history: int = 5) -> list[int]:
    last = current_season(today) // 10000
    return [(year * 10000 + year + 1) for year in range(last - history, last + 1)]


def main() -> None:
    parser = argparse.ArgumentParser(description="Charge l'historique NHL dans la base du job")
    parser.add_argument("--seasons", nargs="*", type=int)
    parser.add_argument("--workers", type=int, default=4)
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    logging.getLogger("httpx").setLevel(logging.WARNING)
    today = datetime.now(UTC).date()
    seasons = args.seasons or default_seasons(today)
    client = NhlClient(RawCache(RAW_CACHE_DIR / "nhl"))
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        report = ingest_seasons(client, store, seasons, today, workers=args.workers)
    finally:
        client.close()
        store.close()
    logging.info(
        "terminé : %s matchs au calendrier, %s chargés, %s déjà en base, %s anomalies",
        report.scheduled,
        report.stored,
        report.skipped_existing,
        len(report.anomalies),
    )
    for anomaly in report.anomalies:
        logging.warning("anomalie %s", anomaly)


if __name__ == "__main__":
    main()
