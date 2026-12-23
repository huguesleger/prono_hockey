# Backtest buteurs DEL — modèle v1

Chaque joueur est jugé avant le match, avec ses seuls matchs passés : rythme de buts par match (pas de temps de glace ni de xG dans cette ligue), ramené vers la moyenne du poste, buts attendus de son équipe ce soir. Pari jugé prolongation comprise, tirs au but exclus.

Limite : le backtest connaît les joueurs réellement alignés. En production l'alignement est prévu (effectif du dernier match), donc un peu moins sûr.

Paramètres : `backend/params/del_scorers_v1.json` (demi-vie 365 j, poids des buts réels 1.00, retour vers la moyenne 10 matchs, exposant équipe 1.0, échelle 1.023).

## Saisons de réglage 2022-23 à 2024-25 (47 657 joueurs-matchs)

Log loss : modèle 0.3716, naïf (taux moyen du poste) 0.3886. Buteurs annoncés en moyenne 13.8 %, réels 13.8 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 19583 | 5.7 % | 5.6 % |
| 10 à 20 % | 16032 | 14.9 % | 15.2 % |
| 20 à 30 % | 10078 | 24.2 % | 24.5 % |
| 30 à 40 % | 1871 | 33.1 % | 30.6 % |
| 40 à 100 % | 93 | 42.6 % | 38.7 % |

Sélection ≥ 40 % : 93 paris, 1.4 par jour de match quand il y en a, annoncés à 42.6 %, réussis 38.7 %.

## Validation 2025-26 (15 106 joueurs-matchs)

Log loss : modèle 0.3902, naïf (taux moyen du poste) 0.4098. Buteurs annoncés en moyenne 14.6 %, réels 14.8 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 5790 | 5.7 % | 6.1 % |
| 10 à 20 % | 5157 | 15.0 % | 15.6 % |
| 20 à 30 % | 3309 | 24.1 % | 24.1 % |
| 30 à 40 % | 713 | 33.5 % | 32.7 % |
| 40 à 100 % | 137 | 44.7 % | 38.0 % |

Sélection ≥ 40 % : 137 paris, 2.0 par jour de match quand il y en a, annoncés à 44.7 %, réussis 38.0 %.

## Saison en cours 2026-27 (7 356 joueurs-matchs)

Log loss : modèle 0.3764, naïf (taux moyen du poste) 0.3910. Buteurs annoncés en moyenne 14.3 %, réels 13.8 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 2807 | 6.0 % | 5.6 % |
| 10 à 20 % | 2596 | 14.9 % | 15.2 % |
| 20 à 30 % | 1655 | 23.9 % | 22.8 % |
| 30 à 40 % | 245 | 33.2 % | 26.5 % |
| 40 à 100 % | 53 | 43.9 % | 43.4 % |

Sélection ≥ 40 % : 53 paris, 1.7 par jour de match quand il y en a, annoncés à 43.9 %, réussis 43.4 %.
