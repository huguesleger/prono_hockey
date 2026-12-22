import gzip
import json
import re
from pathlib import Path
from typing import Any


class RawCache:
    def __init__(self, root: Path) -> None:
        self._root = root

    def _path(self, key: str) -> Path:
        return self._root / f"{re.sub(r'[^A-Za-z0-9/_.-]', '_', key.strip('/'))}.json.gz"

    def get(self, key: str) -> dict[str, Any] | None:
        path = self._path(key)
        return json.loads(gzip.decompress(path.read_bytes())) if path.exists() else None

    def put(self, key: str, value: dict[str, Any]) -> None:
        path = self._path(key)
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(".tmp")
        tmp.write_bytes(gzip.compress(json.dumps(value, separators=(",", ":")).encode()))
        tmp.replace(path)
