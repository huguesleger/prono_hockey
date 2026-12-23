# Backtest DEL — modèle v1

Walk-forward : chaque journée est prédite avec un modèle entraîné uniquement sur les matchs précédents. Résultat jugé sur le score à 60 minutes. Paramètres réglés sur 2022-23 à 2024-25, puis figés pour la validation 2025-26 (jamais vue pendant le réglage) et la saison en cours. Pas de calibration finale : elle dégradait les probabilités au backtest, le modèle final est l'assemblage brut (Poisson avec inflation du nul + Elo).

Paramètres : `backend/params/del_v1.json`.

## Validation 2025-26 (406 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0165 | 0.6149 | 49.0 % | 65.0 % | 19.9 % / 16.0 % | 5.9 / 17.1 pts |
| Elo | 0.9694 | 0.5771 | 56.9 % | 72.9 % | 20.2 % / 16.0 % | 6.2 / 15.6 pts |
| Poisson | 0.9605 | 0.5708 | 57.4 % | 73.4 % | 20.8 % / 16.0 % | 5.6 / 14.8 pts |
| Assemblage brut | 0.9623 | 0.5719 | 56.9 % | 72.9 % | 20.5 % / 16.0 % | 5.6 / 21.4 pts |
| Final (affiché dans l'app) | 0.9623 | 0.5719 | 56.9 % | 72.9 % | 20.5 % / 16.0 % | 5.6 / 21.4 pts |
| Toujours domicile | — | — | 49.0 % | — | — | — |

Calibration du modèle final : écart observé 5.6 pts. Un modèle parfaitement calibré donnerait par hasard 5.5 pts en médiane (95 % des tirages sous 7.0 pts) : dans la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 153 | 37.7 % | 62.7 % | 81.5 % (108) |
| MEDIUM | 183 | 45.1 % | 56.8 % | 71.3 % (174) |
| LOW | 70 | 17.2 % | 44.3 % | 60.0 % (70) |
| Double chance sûre (≥ 75 %) | 131 | 32.3 % | — | 82.4 % |

## Saison en cours 2026-27 (200 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0464 | 0.6310 | 48.0 % | 69.0 % | 18.5 % / 21.0 % | 8.6 / 23.5 pts |
| Elo | 1.0244 | 0.6146 | 53.0 % | 74.0 % | 19.4 % / 21.0 % | 6.8 / 24.9 pts |
| Poisson | 1.0341 | 0.6220 | 52.5 % | 73.5 % | 21.2 % / 21.0 % | 7.6 / 23.3 pts |
| Assemblage brut | 1.0274 | 0.6171 | 54.5 % | 75.5 % | 20.4 % / 21.0 % | 7.5 / 27.0 pts |
| Final (affiché dans l'app) | 1.0274 | 0.6171 | 54.5 % | 75.5 % | 20.4 % / 21.0 % | 7.5 / 27.0 pts |
| Toujours domicile | — | — | 48.0 % | — | — | — |

Calibration du modèle final : écart observé 7.5 pts. Un modèle parfaitement calibré donnerait par hasard 8.1 pts en médiane (95 % des tirages sous 10.0 pts) : dans la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 81 | 40.5 % | 51.9 % | 73.6 % (53) |
| MEDIUM | 87 | 43.5 % | 54.0 % | 75.9 % (83) |
| LOW | 32 | 16.0 % | 62.5 % | 81.2 % (32) |
| Double chance sûre (≥ 75 %) | 56 | 28.0 % | — | 73.2 % |

## Saisons de réglage 2022-23 à 2024-25 (1276 matchs)

| Modèle | Log loss | Brier | Réussite 1N2 | Réussite double chance | P(N) moyenne / nuls réels | Calibration (écart moyen / max) |
| --- | --- | --- | --- | --- | --- | --- |
| Naïf (fréquences) | 1.0572 | 0.6396 | 45.3 % | 66.8 % | 22.3 % / 21.6 % | 3.7 / 9.4 pts |
| Elo | 1.0230 | 0.6131 | 50.2 % | 71.7 % | 21.9 % / 21.6 % | 3.5 / 9.6 pts |
| Poisson | 1.0225 | 0.6131 | 50.2 % | 71.8 % | 21.6 % / 21.6 % | 2.9 / 7.0 pts |
| Assemblage brut | 1.0210 | 0.6120 | 50.2 % | 71.8 % | 21.7 % / 21.6 % | 3.0 / 9.7 pts |
| Final (affiché dans l'app) | 1.0210 | 0.6120 | 50.2 % | 71.8 % | 21.7 % / 21.6 % | 3.0 / 9.7 pts |
| Toujours domicile | — | — | 45.3 % | — | — | — |

Calibration du modèle final : écart observé 3.0 pts. Un modèle parfaitement calibré donnerait par hasard 3.2 pts en médiane (95 % des tirages sous 4.2 pts) : dans la marge du hasard.

Règles de décision (mode réussite) :

| Confiance | Matchs | Part | Prono juste | Double chance juste |
| --- | --- | --- | --- | --- |
| HIGH | 512 | 40.1 % | 57.4 % | 81.3 % (327) |
| MEDIUM | 493 | 38.6 % | 46.5 % | 68.9 % (489) |
| LOW | 271 | 21.2 % | 43.5 % | 66.1 % (271) |
| Double chance sûre (≥ 75 %) | 359 | 28.1 % | — | 80.5 % |
