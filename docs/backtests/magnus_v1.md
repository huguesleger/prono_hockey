# Backtest Ligue Magnus — modèle v1

Walk-forward : chaque journée est prédite avec un modèle entraîné uniquement sur les matchs précédents. Résultat jugé sur le score à 60 minutes. Paramètres réglés sur 2022-23 à 2024-25, puis figés pour la validation 2025-26 (jamais vue pendant le réglage) et la saison en cours. Pas de calibration finale : elle dégradait les probabilités au backtest, le modèle final est l'assemblage brut (Poisson avec inflation du nul + Elo).

Paramètres : `backend/params/magnus_v1.json`.

## Validation 2025-26 (314 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0426 | 0.6290 | 48.7 % | 68.8 % | 17.3 % / 20.1 % | 7.8 / 17.4 pts |
| Elo | 0.9660 | 0.5710 | 56.4 % | 76.4 % | 17.0 % / 20.1 % | 6.0 / 15.3 pts |
| Poisson | 0.9604 | 0.5668 | 55.4 % | 75.5 % | 17.1 % / 20.1 % | 7.1 / 14.2 pts |
| Assemblage brut | 0.9603 | 0.5667 | 55.4 % | 75.5 % | 17.1 % / 20.1 % | 7.7 / 18.0 pts |
| Final (affiché dans l'app) | 0.9603 | 0.5667 | 55.4 % | 75.5 % | 17.1 % / 20.1 % | 7.7 / 18.0 pts |
| Toujours domicile | — | — | 48.7 % | — | — | — |

Calibration du modèle final : écart observé 7.7 pts. Un modèle parfaitement calibré donnerait par hasard 6.0 pts en médiane (95 % des tirages sous 7.6 pts) : HORS de la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 176 | 56.1 % | 63.6 % | 79.7 % (133) |
| MEDIUM | 104 | 33.1 % | 51.0 % | 69.5 % (95) |
| LOW | 34 | 10.8 % | 26.5 % | 58.8 % (34) |
| Double chance sûre (≥ 75 %) | 150 | 47.8 % | — | 81.3 % |

## Saison en cours 2026-27 (146 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0367 | 0.6273 | 47.3 % | 65.8 % | 19.4 % / 18.5 % | 13.4 / 35.9 pts |
| Elo | 0.9296 | 0.5472 | 56.8 % | 75.3 % | 18.3 % / 18.5 % | 9.3 / 33.9 pts |
| Poisson | 0.9091 | 0.5333 | 59.6 % | 78.1 % | 17.0 % / 18.5 % | 8.4 / 26.3 pts |
| Assemblage brut | 0.9143 | 0.5364 | 58.9 % | 77.4 % | 17.5 % / 18.5 % | 7.1 / 29.5 pts |
| Final (affiché dans l'app) | 0.9143 | 0.5364 | 58.9 % | 77.4 % | 17.5 % / 18.5 % | 7.1 / 29.5 pts |
| Toujours domicile | — | — | 47.3 % | — | — | — |

Calibration du modèle final : écart observé 7.1 pts. Un modèle parfaitement calibré donnerait par hasard 8.8 pts en médiane (95 % des tirages sous 11.3 pts) : dans la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 86 | 58.9 % | 66.3 % | 92.0 % (50) |
| MEDIUM | 52 | 35.6 % | 48.1 % | 64.0 % (50) |
| LOW | 8 | 5.5 % | 50.0 % | 87.5 % (8) |
| Double chance sûre (≥ 75 %) | 63 | 43.2 % | — | 92.1 % |

## Saisons de réglage 2022-23 à 2024-25 (936 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0186 | 0.6166 | 48.4 % | 65.0 % | 16.8 % / 16.6 % | 4.6 / 10.0 pts |
| Elo | 0.9096 | 0.5332 | 59.7 % | 76.3 % | 16.3 % / 16.6 % | 3.6 / 12.5 pts |
| Poisson | 0.9036 | 0.5315 | 59.3 % | 75.9 % | 16.4 % / 16.6 % | 3.2 / 8.4 pts |
| Assemblage brut | 0.9016 | 0.5299 | 59.8 % | 76.4 % | 16.4 % / 16.6 % | 2.8 / 9.7 pts |
| Final (affiché dans l'app) | 0.9016 | 0.5299 | 59.8 % | 76.4 % | 16.4 % / 16.6 % | 2.8 / 9.7 pts |
| Toujours domicile | — | — | 48.4 % | — | — | — |

Calibration du modèle final : écart observé 2.8 pts. Un modèle parfaitement calibré donnerait par hasard 3.4 pts en médiane (95 % des tirages sous 4.2 pts) : dans la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 549 | 58.7 % | 64.8 % | 85.7 % (413) |
| MEDIUM | 301 | 32.2 % | 54.5 % | 71.5 % (267) |
| LOW | 86 | 9.2 % | 46.5 % | 65.1 % (86) |
| Double chance sûre (≥ 75 %) | 510 | 54.5 % | — | 84.3 % |
