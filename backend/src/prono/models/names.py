import re
import unicodedata
from collections.abc import Iterable

from prono.storage.base import PlayerEntry

NON_LETTERS = re.compile(r"[^a-z ]+")
SPACES = re.compile(r"\s+")


def normalize(name: str) -> str:
    ascii_name = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    return SPACES.sub(" ", NON_LETTERS.sub(" ", ascii_name.replace("-", " "))).strip()


def initial_key(first_name: str, last_name: str) -> str:
    return f"{normalize(first_name)[:1]} {normalize(last_name)}"


class NameResolver:
    def __init__(self, players: Iterable[PlayerEntry]) -> None:
        self._by_name: dict[str, list[PlayerEntry]] = {}
        self._by_initial: dict[str, list[PlayerEntry]] = {}
        for player in players:
            self._by_name.setdefault(normalize(f"{player.first_name} {player.last_name}"), []).append(player)
            self._by_initial.setdefault(initial_key(player.first_name, player.last_name), []).append(player)

    @staticmethod
    def _pick(candidates: list[PlayerEntry], team_id: int, goalie: bool | None, team_only: bool) -> int | None:
        kept = [p for p in candidates if goalie is None or (p.position == "G") == goalie]
        on_team = [p for p in kept if p.last_team_id == team_id]
        chosen = on_team if on_team or team_only else kept
        return chosen[0].id if len(chosen) == 1 else None

    def resolve(self, name: str, team_id: int, goalie: bool | None = None) -> int | None:
        exact = self._pick(self._by_name.get(normalize(name), []), team_id, goalie, team_only=False)
        first, _, last = name.partition(" ")
        return (
            exact
            if exact is not None
            else self._pick(self._by_initial.get(initial_key(first, last), []), team_id, goalie, team_only=True)
        )
