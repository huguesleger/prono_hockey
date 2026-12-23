import argparse
import logging
from datetime import UTC, datetime

from prono.config import HISTORY_DB, RAW_CACHE_DIR
from prono.ingest.del_client import DelClient
from prono.ingest.del_ingest import ingest_del
from prono.ingest.raw_cache import RawCache
from prono.jobs.load_history import default_seasons
from prono.storage.sqlite_store import SqliteHistoryStore


def main() -> None:
    parser = argparse.ArgumentParser(description="Charge l'historique DEL dans la base du job")
    parser.add_argument("--seasons", nargs="*", type=int)
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    logging.getLogger("httpx").setLevel(logging.WARNING)
    seasons = args.seasons or default_seasons(datetime.now(UTC).date())
    client = DelClient(RawCache(RAW_CACHE_DIR))
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        report = ingest_del(client, store, seasons)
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
