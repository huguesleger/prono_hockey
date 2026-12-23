# Backtest buteurs Ligue Magnus — modèle v1

Chaque joueur est jugé avant le match, avec ses seuls matchs passés : rythme de buts par match (pas de temps de glace ni de xG dans cette ligue), ramené vers la moyenne du poste, buts attendus de son équipe ce soir. Pari jugé prolongation comprise, tirs au but exclus.

Limite : le backtest connaît les joueurs réellement alignés. En production l'alignement est prévu (effectif du dernier match), donc un peu moins sûr.

Paramètres : `backend/params/magnus_scorers_v1.json` (demi-vie 365 j, poids des buts réels 1.00, retour vers la moyenne 10 matchs, exposant équipe 1.0, échelle 1.006).

## Saisons de réglage 2022-23 à 2024-25 (33 470 joueurs-matchs)

Log loss : modèle 0.3959, naïf (taux moyen du poste) 0.4154. Buteurs annoncés en moyenne 15.4 %, réels 15.4 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 11958 | 6.0 % | 6.0 % |
| 10 à 20 % | 11706 | 14.8 % | 14.8 % |
| 20 à 30 % | 7025 | 24.3 % | 24.7 % |
| 30 à 40 % | 2318 | 34.0 % | 32.7 % |
| 40 à 100 % | 463 | 44.1 % | 42.3 % |

Sélection ≥ 40 % : 463 paris, 2.6 par jour de match quand il y en a, annoncés à 44.1 %, réussis 42.3 %.

## Validation 2025-26 (11 299 joueurs-matchs)

Log loss : modèle 0.3881, naïf (taux moyen du poste) 0.4071. Buteurs annoncés en moyenne 14.8 %, réels 14.6 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 4210 | 6.2 % | 6.3 % |
| 10 à 20 % | 4065 | 14.8 % | 14.7 % |
| 20 à 30 % | 2343 | 24.2 % | 24.4 % |
| 30 à 40 % | 593 | 33.6 % | 31.0 % |
| 40 à 100 % | 88 | 44.0 % | 40.9 % |

Sélection ≥ 40 % : 88 paris, 1.8 par jour de match quand il y en a, annoncés à 44.0 %, réussis 40.9 %.

## Saison en cours 2026-27 (5 241 joueurs-matchs)

Log loss : modèle 0.3972, naïf (taux moyen du poste) 0.4162. Buteurs annoncés en moyenne 15.0 %, réels 15.3 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 1919 | 6.3 % | 6.9 % |
| 10 à 20 % | 1842 | 14.8 % | 14.5 % |
| 20 à 30 % | 1136 | 24.1 % | 24.0 % |
| 30 à 40 % | 297 | 33.5 % | 36.0 % |
| 40 à 100 % | 47 | 44.1 % | 46.8 % |

Sélection ≥ 40 % : 47 paris, 2.4 par jour de match quand il y en a, annoncés à 44.1 %, réussis 46.8 %.
