import argparse
import itertools
import json
import logging
from dataclasses import asdict, replace
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.optimize import minimize_scalar

from prono.backtest.walk_forward import LEAGUES, TUNE_SEASONS
from prono.config import DATA_DIR, HISTORY_DB, NHL
from prono.models.params_store import PARAMS_DIR
from prono.models.scorers import (
    ScorerParams,
    fit_priors,
    player_game_frame,
    scorer_features,
    scorer_probability,
    target,
    team_goal_frame,
)
from prono.models.xg import XgModel
from prono.storage.sqlite_store import SqliteHistoryStore

log = logging.getLogger(__name__)

DOCS = Path(__file__).resolve().parents[4] / "docs" / "backtests"
HALF_LIVES = (180.0, 365.0, 730.0)
PRIOR_MINUTES = (25.0, 50.0, 100.0, 150.0, 300.0, 600.0)
GOAL_WEIGHTS = (0.0, 0.25, 0.5, 0.75, 1.0)
TEAM_EXPONENTS = (0.0, 0.5, 1.0, 1.5)
BUCKETS = (0.0, 0.1, 0.2, 0.3, 0.4, 1.0)
SELECTION = 0.4
EPS = 1e-9


def scorers_params_path(version: str) -> Path:
    return PARAMS_DIR / f"nhl_scorers_{version}.json"


def save_scorer_params(version: str, params: ScorerParams, extra: dict) -> Path:
    path = scorers_params_path(version)
    path.write_text(json.dumps({"params": asdict(params), **extra}, indent=2, ensure_ascii=False))
    return path


def load_scorer_params(version: str) -> ScorerParams:
    return ScorerParams(**json.loads(scorers_params_path(version).read_text())["params"])


def log_loss(p: np.ndarray, y: np.ndarray) -> float:
    p = np.clip(p, EPS, 1 - EPS)
    return float(-np.mean(y * np.log(p) + (1 - y) * np.log(1 - p)))


def load_inputs() -> tuple[pd.DataFrame, pd.DataFrame, set[int]]:
    league = LEAGUES[NHL]
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        games = store.games_frame(NHL)
        shots = store.shots_frame(NHL)
        train = set(league.train_seasons)
        xg = XgModel().fit(shots[shots["game_id"].isin(games.loc[games["season"].isin(train), "id"])])
        frame = player_game_frame(store.player_games_frame(NHL), games, shots, store.goals_frame(NHL), xg)
    finally:
        store.close()
    lambdas = pd.read_csv(DATA_DIR / "backtest_nhl_v1.csv", usecols=["id", "lam_home", "lam_away"])
    frame = frame.merge(lambdas.rename(columns={"id": "game_id"}), on="game_id", how="left")
    frame["lam_team"] = np.where(frame["is_home"] == 1, frame["lam_home"], frame["lam_away"])
    return frame, team_goal_frame(games), train


def _fit_scale(features: pd.DataFrame, params: ScorerParams, y: np.ndarray) -> tuple[float, float]:
    lam = features["lam_team"].to_numpy()

    def loss(log_scale: float) -> float:
        return log_loss(scorer_probability(features, lam, replace(params, scale=float(np.exp(log_scale)))), y)

    result = minimize_scalar(loss, bounds=(-1.0, 1.0), method="bounded")
    return float(np.exp(result.x)), float(result.fun)


def tune(frame: pd.DataFrame, team_goals: pd.DataFrame, train: set[int]) -> tuple[ScorerParams, float]:
    best: tuple[float, ScorerParams] | None = None
    mask = frame["season"].isin(TUNE_SEASONS) & frame["lam_team"].notna()
    for half_life, weight, prior in itertools.product(HALF_LIVES, GOAL_WEIGHTS, PRIOR_MINUTES):
        base = ScorerParams(half_life_days=half_life, goal_weight=weight, prior_minutes=prior)
        priors = fit_priors(frame, team_goals, train, weight)
        features = scorer_features(frame, team_goals, priors, base)[mask]
        y = target(features, base)
        for exponent in TEAM_EXPONENTS:
            params = replace(base, team_exponent=exponent)
            scale, loss = _fit_scale(features, params, y)
            if best is None or loss < best[0]:
                best = (loss, replace(params, scale=scale))
                log.info("meilleur %.5f : %s", loss, best[1])
    assert best is not None
    return best[1], best[0]


def evaluate(frame: pd.DataFrame, team_goals: pd.DataFrame, train: set[int], params: ScorerParams) -> pd.DataFrame:
    priors = fit_priors(frame, team_goals, train, params.goal_weight)
    features = scorer_features(frame, team_goals, priors, params)
    scored = features[features["lam_team"].notna()].copy()
    scored["p"] = scorer_probability(scored, scored["lam_team"].to_numpy(), params)
    scored["y"] = target(scored, params)
    burn_in = features[features["season"].isin(train)]
    naive = (target(burn_in, params) > 0).astype(float)
    scored["p_naive"] = scored["group"].map(burn_in.assign(y=naive).groupby("group")["y"].mean())
    return scored


def _section(title: str, rows: pd.DataFrame) -> list[str]:
    lines = [f"## {title} ({len(rows):,} joueurs-matchs)".replace(",", " "), ""]
    lines += [
        f"Log loss : modèle {log_loss(rows['p'].to_numpy(), rows['y'].to_numpy()):.4f}, "
        f"naïf (taux moyen du poste) {log_loss(rows['p_naive'].to_numpy(), rows['y'].to_numpy()):.4f}. "
        f"Buteurs annoncés en moyenne {rows['p'].mean() * 100:.1f} %, réels {rows['y'].mean() * 100:.1f} %.",
        "",
        "| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |",
        "| --- | --- | --- | --- |",
    ]
    bins = pd.cut(rows["p"], BUCKETS, right=False)
    for interval, group in rows.groupby(bins, observed=True):
        lines.append(
            f"| {interval.left * 100:.0f} à {interval.right * 100:.0f} % | {len(group)} "
            f"| {group['p'].mean() * 100:.1f} % | {group['y'].mean() * 100:.1f} % |"
        )
    selected = rows[rows["p"] >= SELECTION]
    by_day = selected.groupby("day").size()
    lines += [
        "",
        f"Sélection ≥ 40 % : {len(selected)} paris, {by_day.mean() if len(by_day) else 0:.1f} par jour de match "
        f"quand il y en a, annoncés à {selected['p'].mean() * 100:.1f} %, "
        f"réussis {selected['y'].mean() * 100:.1f} %."
        if len(selected)
        else "Sélection ≥ 40 % : aucun joueur.",
        "",
    ]
    return lines


def report(scored: pd.DataFrame, params: ScorerParams, version: str) -> Path:
    league = LEAGUES[NHL]
    blocks = [
        ("Saisons de réglage 2022-23 à 2024-25", scored["season"].isin(TUNE_SEASONS)),
        ("Validation 2025-26", scored["season"] == league.validation_season),
        ("Saison en cours 2026-27", scored["season"] == league.live_season),
    ]
    rule = "prolongation comprise, tirs au but exclus" if params.include_overtime else "temps réglementaire seul"
    lines = [
        f"# Backtest buteurs NHL — modèle {version}",
        "",
        "Chaque joueur est jugé avant le match, avec ses seuls matchs passés : rythme de buts par minute "
        "(buts réels et xG individuel mélangés, ramené vers la moyenne du poste), temps de glace prévu "
        f"(10 derniers matchs pondérés), buts attendus de son équipe ce soir. Pari jugé {rule}.",
        "",
        "Limite : le backtest connaît les joueurs réellement alignés. En production l'alignement est prévu "
        "(effectif du dernier match), donc un peu moins sûr.",
        "",
        f"Paramètres : `backend/params/nhl_scorers_{version}.json` (demi-vie {params.half_life_days:.0f} j, "
        f"poids des buts réels {params.goal_weight:.2f}, retour vers la moyenne {params.prior_minutes:.0f} min, "
        f"exposant équipe {params.team_exponent:.1f}, échelle {params.scale:.3f}).",
        "",
    ]
    for title, mask in blocks:
        lines += _section(title, scored[mask])
    path = DOCS / f"scorers_{version}.md"
    path.write_text("\n".join(lines))
    return path


def main() -> None:
    parser = argparse.ArgumentParser(description="Réglage et backtest des buteurs NHL")
    parser.add_argument("--version", default="v1")
    parser.add_argument("--skip-tune", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    frame, team_goals, train = load_inputs()
    if args.skip_tune:
        params = load_scorer_params(args.version)
    else:
        params, loss = tune(frame, team_goals, train)
        save_scorer_params(args.version, params, {"reglage": {"saisons": list(TUNE_SEASONS), "log_loss": loss}})
    scored = evaluate(frame, team_goals, train, params)
    log.info("rapport : %s", report(scored, params, args.version))


if __name__ == "__main__":
    main()
