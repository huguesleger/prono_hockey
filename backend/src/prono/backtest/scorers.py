import argparse
import itertools
import json
import logging
from dataclasses import asdict, replace
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.optimize import minimize_scalar

from prono.backtest.walk_forward import LEAGUES, TUNE_SEASONS, LeagueConfig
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
PRIOR_GAMES = (2.0, 5.0, 10.0, 20.0, 40.0, 80.0)
GOAL_WEIGHTS = (0.0, 0.25, 0.5, 0.75, 1.0)
TEAM_EXPONENTS = (0.0, 0.5, 1.0, 1.5)
BUCKETS = (0.0, 0.1, 0.2, 0.3, 0.4, 1.0)
SELECTION = 0.4
EPS = 1e-9


def scorers_params_path(version: str, league: str = NHL) -> Path:
    return PARAMS_DIR / f"{league.lower()}_scorers_{version}.json"


def save_scorer_params(version: str, params: ScorerParams, extra: dict, league: str = NHL) -> Path:
    path = scorers_params_path(version, league)
    path.write_text(json.dumps({"params": asdict(params), **extra}, indent=2, ensure_ascii=False))
    return path


def load_scorer_params(version: str, league: str = NHL) -> ScorerParams:
    return ScorerParams(**json.loads(scorers_params_path(version, league).read_text())["params"])


def has_scorer_params(version: str, league: str) -> bool:
    return scorers_params_path(version, league).exists()


def log_loss(p: np.ndarray, y: np.ndarray) -> float:
    p = np.clip(p, EPS, 1 - EPS)
    return float(-np.mean(y * np.log(p) + (1 - y) * np.log(1 - p)))


def load_inputs(league: LeagueConfig) -> tuple[pd.DataFrame, pd.DataFrame, set[int]]:
    store = SqliteHistoryStore(HISTORY_DB)
    try:
        games = store.games_frame(league.code)
        shots = store.shots_frame(league.code)
        train = set(league.train_seasons)
        train_shots = shots[shots["game_id"].isin(games.loc[games["season"].isin(train), "id"])]
        xg = XgModel().fit(train_shots) if league.use_xg else None
        frame = player_game_frame(
            store.player_games_frame(league.code), games, shots, store.goals_frame(league.code), xg, not league.use_xg
        )
    finally:
        store.close()
    lambdas = pd.read_csv(DATA_DIR / f"backtest_{league.code.lower()}_v1.csv", usecols=["id", "lam_home", "lam_away"])
    frame = frame.merge(lambdas.rename(columns={"id": "game_id"}), on="game_id", how="left")
    frame["lam_team"] = np.where(frame["is_home"] == 1, frame["lam_home"], frame["lam_away"])
    return frame, team_goal_frame(games), train


def _fit_scale(features: pd.DataFrame, params: ScorerParams, y: np.ndarray) -> tuple[float, float]:
    lam = features["lam_team"].to_numpy()

    def loss(log_scale: float) -> float:
        return log_loss(scorer_probability(features, lam, replace(params, scale=float(np.exp(log_scale)))), y)

    result = minimize_scalar(loss, bounds=(-1.0, 1.0), method="bounded")
    return float(np.exp(result.x)), float(result.fun)


def tune(
    frame: pd.DataFrame, team_goals: pd.DataFrame, train: set[int], per_game: bool = False
) -> tuple[ScorerParams, float]:
    best: tuple[float, ScorerParams] | None = None
    mask = frame["season"].isin(TUNE_SEASONS) & frame["lam_team"].notna()
    weights, priors_grid = ((1.0,), PRIOR_GAMES) if per_game else (GOAL_WEIGHTS, PRIOR_MINUTES)
    for half_life, weight, prior in itertools.product(HALF_LIVES, weights, priors_grid):
        base = ScorerParams(half_life_days=half_life, goal_weight=weight, prior_minutes=prior, per_game=per_game)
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


def _method(params: ScorerParams) -> str:
    return (
        "rythme de buts par match (pas de temps de glace ni de xG dans cette ligue), ramené vers la moyenne "
        "du poste, buts attendus de son équipe ce soir"
        if params.per_game
        else "rythme de buts par minute (buts réels et xG individuel mélangés, ramené vers la moyenne du poste), "
        "temps de glace prévu (10 derniers matchs pondérés), buts attendus de son équipe ce soir"
    )


def report(scored: pd.DataFrame, params: ScorerParams, version: str, league: LeagueConfig) -> Path:
    blocks = [
        ("Saisons de réglage 2022-23 à 2024-25", scored["season"].isin(TUNE_SEASONS)),
        ("Validation 2025-26", scored["season"] == league.validation_season),
        ("Saison en cours 2026-27", scored["season"] == league.live_season),
    ]
    rule = "prolongation comprise, tirs au but exclus" if params.include_overtime else "temps réglementaire seul"
    lines = [
        f"# Backtest buteurs {league.label} — modèle {version}",
        "",
        f"Chaque joueur est jugé avant le match, avec ses seuls matchs passés : {_method(params)}. Pari jugé {rule}.",
        "",
        "Limite : le backtest connaît les joueurs réellement alignés. En production l'alignement est prévu "
        "(effectif du dernier match), donc un peu moins sûr.",
        "",
        f"Paramètres : `backend/params/{league.code.lower()}_scorers_{version}.json` "
        f"(demi-vie {params.half_life_days:.0f} j, poids des buts réels {params.goal_weight:.2f}, "
        f"retour vers la moyenne {params.prior_minutes:.0f} {'matchs' if params.per_game else 'min'}, "
        f"exposant équipe {params.team_exponent:.1f}, échelle {params.scale:.3f}).",
        "",
    ]
    for title, mask in blocks:
        lines += _section(title, scored[mask])
    prefix = "" if league.code == NHL else f"{league.code.lower()}_"
    path = DOCS / f"{prefix}scorers_{version}.md"
    path.write_text("\n".join(lines))
    return path


def main() -> None:
    parser = argparse.ArgumentParser(description="Réglage et backtest des buteurs")
    parser.add_argument("--league", default=NHL, choices=sorted(LEAGUES))
    parser.add_argument("--version", default="v1")
    parser.add_argument("--skip-tune", action="store_true")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    league = LEAGUES[args.league]
    frame, team_goals, train = load_inputs(league)
    if args.skip_tune:
        params = load_scorer_params(args.version, league.code)
    else:
        params, loss = tune(frame, team_goals, train, not league.use_xg)
        save_scorer_params(
            args.version, params, {"reglage": {"saisons": list(TUNE_SEASONS), "log_loss": loss}}, league.code
        )
    scored = evaluate(frame, team_goals, train, params)
    log.info("rapport : %s", report(scored, params, args.version, league))


if __name__ == "__main__":
    main()
