import argparse
import logging

import numpy as np
import pandas as pd

from prono.backtest.metrics import calibration_noise, summary
from prono.backtest.walk_forward import (
    LEAGUES,
    LeagueConfig,
    assemble,
    load_frame,
    probabilities,
    walk_forward,
)
from prono.config import BACKEND_ROOT, DATA_DIR, HISTORY_DB
from prono.decision.rules import decide_frame, hit
from prono.models.frame import HOME
from prono.models.params_store import load_params
from prono.storage.base import ReplayPrediction
from prono.storage.sqlite_store import SqliteHistoryStore

REPORT_DIR = BACKEND_ROOT.parent / "docs" / "backtests"
MODELS = (
    ("naive", "Naïf (fréquences)"),
    ("elo", "Elo"),
    ("poisson", "Poisson"),
    ("raw", "Assemblage brut"),
    ("final", "Final (affiché dans l'app)"),
)


def _pct(value: float) -> str:
    return f"{value * 100:.1f} %"


def _model_table(preds: pd.DataFrame) -> list[str]:
    y = preds["outcome"].to_numpy()
    lines = [
        "| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels "
        "| Calibration (écart moyen / max) |",
        "| --- | --- | --- | --- | --- | --- | --- |",
    ]
    for prefix, label in MODELS:
        s = summary(probabilities(preds, prefix), y)
        lines.append(
            f"| {label} | {s['log_loss']:.4f} | {s['brier']:.4f} | {_pct(s['reussite_1n2'])} | "
            f"{_pct(s['reussite_double_chance'])} | {_pct(s['p_nul_moyenne'])} / {_pct(s['nuls_reels'])} | "
            f"{s['calibration_ecart_moyen_pts']:.1f} / {s['calibration_ecart_max_pts']:.1f} pts |"
        )
    lines.append(f"| Toujours domicile | — | — | {_pct(float(np.mean(y == HOME)))} | — | — | — |")
    median, p95 = calibration_noise(probabilities(preds, "final"))
    observed = summary(probabilities(preds, "final"), y)["calibration_ecart_moyen_pts"]
    verdict = "dans la marge du hasard" if observed <= p95 else "HORS de la marge du hasard"
    lines += [
        "",
        f"Calibration du modèle final : écart observé {observed:.1f} pts. Un modèle parfaitement calibré "
        f"donnerait par hasard {median:.1f} pts en médiane (95 % des tirages sous {p95:.1f} pts) : {verdict}.",
    ]
    return lines


def _decision_table(preds: pd.DataFrame) -> list[str]:
    decided = decide_frame(preds)
    lines = ["| Confiance | Matchs | Part | Prono juste | Double chance juste |", "| --- | --- | --- | --- | --- |"]
    for level in ("HIGH", "MEDIUM", "LOW"):
        subset = decided[decided["confidence"] == level]
        if subset.empty:
            continue
        doubles = subset[subset["double_chance"].notna()]
        lines.append(
            f"| {level} | {len(subset)} | {_pct(len(subset) / len(decided))} | "
            f"{_pct(hit(subset['pick'], subset['outcome']).mean())} | "
            + (
                f"{_pct(hit(doubles['double_chance'], doubles['outcome']).mean())} ({len(doubles)})"
                if len(doubles)
                else "—"
            )
            + " |"
        )
    safe = decided[decided["double_chance_safe"]]
    if len(safe):
        favorite = np.where(safe["final_p1"] >= safe["final_p2"], "1N", "N2")
        lines.append(
            f"| Double chance sûre (≥ 75 %) | {len(safe)} | {_pct(len(safe) / len(decided))} | — | "
            f"{_pct(hit(pd.Series(favorite, index=safe.index), safe['outcome']).mean())} |"
        )
    return lines


def _section(title: str, preds: pd.DataFrame) -> list[str]:
    return [
        "",
        f"## {title}",
        "",
        *_model_table(preds),
        "",
        "Règles de décision (mode réussite) :",
        "",
        *_decision_table(preds),
    ]


def save_replay(league: LeagueConfig, preds: pd.DataFrame, model_version: str) -> None:
    live = preds[preds["season"] == league.live_season]
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        store.save_replay(
            league.code,
            [
                ReplayPrediction(
                    game_id=int(row.id),
                    model_version=model_version,
                    p1=float(row.final_p1),
                    pn=float(row.final_pn),
                    p2=float(row.final_p2),
                    models_disagree=bool(row.models_disagree),
                )
                for row in live.itertuples()
            ],
        )
    finally:
        store.close()


def main() -> None:
    parser = argparse.ArgumentParser(description="Backtest walk-forward et rapport")
    parser.add_argument("--league", default="NHL", choices=sorted(LEAGUES))
    parser.add_argument("--version", default="v1")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    league = LEAGUES[args.league]
    params = load_params(league.code, args.version)
    frame = load_frame(league)
    seasons = (*league.tune_seasons, league.validation_season, league.live_season)
    preds = assemble(walk_forward(frame, seasons, params), params.ensemble_weight, params.calibrate)
    preds.to_csv(DATA_DIR / f"backtest_{league.code.lower()}_{args.version}.csv", index=False)
    save_replay(league, preds, f"{league.code.lower()}-{args.version}")
    tune = preds[preds["season"].isin(league.tune_seasons)]
    validation = preds[preds["season"] == league.validation_season]
    live = preds[preds["season"] == league.live_season]
    lines = [
        f"# Backtest {league.label} — modèle {args.version}",
        "",
        "Walk-forward : chaque journée est prédite avec un modèle entraîné uniquement sur les matchs précédents. "
        "Résultat jugé sur le score à 60 minutes. Paramètres réglés sur 2022-23 à 2024-25, puis figés pour la "
        "validation 2025-26 (jamais vue pendant le réglage) et la saison en cours. "
        + (
            "La calibration finale d'une saison est apprise sur les prédictions des saisons précédentes uniquement."
            if params.calibrate
            else "Pas de calibration finale : elle dégradait les probabilités au backtest, le modèle final est "
            "l'assemblage brut (Poisson avec inflation du nul + Elo)."
        ),
        "",
        f"Paramètres : `backend/params/{league.code.lower()}_{args.version}.json`.",
        *_section(f"Validation 2025-26 ({len(validation)} matchs)", validation),
        *_section(f"Saison en cours 2026-27 ({len(live)} matchs)", live),
        *_section(f"Saisons de réglage 2022-23 à 2024-25 ({len(tune)} matchs)", tune),
        "",
    ]
    REPORT_DIR.mkdir(parents=True, exist_ok=True)
    path = REPORT_DIR / (f"{args.version}.md" if league.code == "NHL" else f"{league.code.lower()}_{args.version}.md")
    path.write_text("\n".join(lines))
    logging.info("rapport écrit dans %s", path)


if __name__ == "__main__":
    main()
