import argparse
import random
import sqlite3
from pathlib import Path

from prono.config import BACKEND_ROOT, HISTORY_DB, RAW_CACHE_DIR
from prono.ingest.nhl_client import NhlClient
from prono.ingest.nhl_parse import parse_linescore
from prono.ingest.raw_cache import RawCache

REPORT = BACKEND_ROOT.parent / "docs" / "checks" / "regulation_score_50.md"


def _sample(db: sqlite3.Connection, size: int, seed: int) -> list[tuple]:
    rows = db.execute(
        "SELECT g.id, g.start_time_utc, a.abbrev, h.abbrev, g.away_goals_60, g.home_goals_60, "
        "g.away_goals_final, g.home_goals_final, g.last_period_type, "
        "g.away_empty_net_60 + g.home_empty_net_60 "
        "FROM games g JOIN teams h ON h.league = g.league AND h.id = g.home_team_id "
        "JOIN teams a ON a.league = g.league AND a.id = g.away_team_id "
        "WHERE g.league = 'NHL' AND g.home_goals_60 IS NOT NULL ORDER BY g.id"
    ).fetchall()
    by_type = {t: [r for r in rows if r[8] == t] for t in ("REG", "OT", "SO")}
    rng = random.Random(seed)
    quota = {"REG": size - 2 * (size // 4), "OT": size // 4, "SO": size // 4}
    return sorted(
        (r for t, n in quota.items() for r in rng.sample(by_type[t], min(n, len(by_type[t])))),
        key=lambda r: r[1],
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Compare le score à 60 min calculé au score par période de la NHL")
    parser.add_argument("--size", type=int, default=50)
    parser.add_argument("--seed", type=int, default=2026)
    args = parser.parse_args()
    db = sqlite3.connect(HISTORY_DB)
    client = NhlClient(RawCache(RAW_CACHE_DIR / "nhl"))
    lines = []
    failures = 0
    for game_id, start, away, home, a60, h60, af, hf, last, en in _sample(db, args.size, args.seed):
        linescore = parse_linescore(client.right_rail(game_id))
        ok = linescore == (h60, a60)
        failures += 0 if ok else 1
        expected = "—" if linescore is None else f"{linescore[1]}-{linescore[0]}"
        lines.append(
            f"| {start[:10]} | {away} @ {home} | {af}-{hf} ({last}) | {a60}-{h60} | {en} | {expected} | "
            f"{'✅' if ok else '❌'} | [nhl.com](https://www.nhl.com/gamecenter/{game_id}) |"
        )
    client.close()
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text(
        "\n".join(
            [
                "# Contrôle du score à 60 minutes (50 matchs)",
                "",
                "Score calculé depuis le play-by-play (périodes 1 à 3) comparé au score par période publié par la NHL "
                "(`/gamecenter/{id}/right-rail`, source indépendante). Échantillon aléatoire : 50 % de matchs gagnés "
                "en temps réglementaire, 25 % en prolongation, 25 % aux tirs au but. Scores écrits extérieur-domicile.",
                "",
                f"Résultat : {len(lines) - failures}/{len(lines)} identiques.",
                "",
                "| Date (UTC) | Match | Score final | Score 60 min calculé | Buts cage vide | Score 60 min NHL "
                "| OK | Lien |",
                "| --- | --- | --- | --- | --- | --- | --- | --- |",
                *lines,
                "",
            ]
        )
    )
    print(f"{len(lines) - failures}/{len(lines)} identiques -> {Path(REPORT)}")


if __name__ == "__main__":
    main()
