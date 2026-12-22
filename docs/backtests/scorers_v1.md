# Backtest buteurs NHL — modèle v1

Chaque joueur est jugé avant le match, avec ses seuls matchs passés : rythme de buts par minute (buts réels et xG individuel mélangés, ramené vers la moyenne du poste), temps de glace prévu (10 derniers matchs pondérés), buts attendus de son équipe ce soir. Pari jugé prolongation comprise, tirs au but exclus.

Limite : le backtest connaît les joueurs réellement alignés. En production l'alignement est prévu (effectif du dernier match), donc un peu moins sûr.

Paramètres : `backend/params/nhl_scorers_v1.json` (demi-vie 365 j, poids des buts réels 0.50, retour vers la moyenne 100 min, exposant équipe 1.0, échelle 0.997).

## Saisons de réglage 2022-23 à 2024-25 (151 091 joueurs-matchs)

Log loss : modèle 0.3906, naïf (taux moyen du poste) 0.4108. Buteurs annoncés en moyenne 15.2 %, réels 15.2 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 52649 | 6.1 % | 5.9 % |
| 10 à 20 % | 56245 | 14.6 % | 14.0 % |
| 20 à 30 % | 30083 | 24.4 % | 25.2 % |
| 30 à 40 % | 10847 | 33.7 % | 34.9 % |
| 40 à 100 % | 1267 | 42.9 % | 45.1 % |

Sélection ≥ 40 % : 1267 paris, 2.8 par jour de match quand il y en a, annoncés à 42.9 %, réussis 45.1 %.

## Validation 2025-26 (50 183 joueurs-matchs)

Log loss : modèle 0.3922, naïf (taux moyen du poste) 0.4121. Buteurs annoncés en moyenne 15.7 %, réels 15.2 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 16557 | 6.2 % | 5.9 % |
| 10 à 20 % | 18288 | 14.5 % | 13.5 % |
| 20 à 30 % | 10803 | 24.3 % | 24.3 % |
| 30 à 40 % | 4197 | 33.7 % | 33.8 % |
| 40 à 100 % | 338 | 42.1 % | 40.2 % |

Sélection ≥ 40 % : 338 paris, 2.5 par jour de match quand il y en a, annoncés à 42.1 %, réussis 40.2 %.

## Saison en cours 2026-27 (21 204 joueurs-matchs)

Log loss : modèle 0.3964, naïf (taux moyen du poste) 0.4155. Buteurs annoncés en moyenne 16.1 %, réels 15.3 %.

| Probabilité annoncée | Joueurs-matchs | Moyenne annoncée | A marqué |
| --- | --- | --- | --- |
| 0 à 10 % | 6702 | 6.2 % | 5.7 % |
| 10 à 20 % | 7721 | 14.8 % | 13.9 % |
| 20 à 30 % | 4812 | 24.4 % | 22.8 % |
| 30 à 40 % | 1762 | 34.0 % | 34.0 % |
| 40 à 100 % | 207 | 42.9 % | 45.4 % |

Sélection ≥ 40 % : 207 paris, 3.0 par jour de match quand il y en a, annoncés à 42.9 %, réussis 45.4 %.
