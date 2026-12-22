from pathlib import Path

from pydantic import BaseModel


def write_json(directory: Path, name: str, content: BaseModel) -> Path:
    directory.mkdir(parents=True, exist_ok=True)
    path = directory / name
    tmp = path.with_suffix(".tmp")
    tmp.write_text(content.model_dump_json(indent=None))
    tmp.replace(path)
    return path
