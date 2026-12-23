from pathlib import Path

BACKEND_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = BACKEND_ROOT / "data"
HISTORY_DB = DATA_DIR / "history.sqlite"
RAW_CACHE_DIR = DATA_DIR / "raw"
NHL = "NHL"
NHL_GAME_TYPES = {2, 3}
MAGNUS = "MAGNUS"
DEL = "DEL"
