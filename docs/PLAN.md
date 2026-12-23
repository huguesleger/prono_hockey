# Prono Hockey — plan de travail

Référence : `docs/SPEC.md`. Une case se coche (`[x]`) seulement quand la tâche est faite **et vérifiée** (tests verts, analyse propre, ou contrôle manuel noté). Chaque phase se termine par un critère de passage : on ne commence pas la phase suivante tant qu'il n'est pas atteint.

## Phase -1 — Cadrage et socle

- [x] Règles de l'app et de dev (`CLAUDE.md`), adaptées de MemoryGift
- [x] Spec copiée dans `docs/SPEC.md`
- [x] Plan avec checklist (`docs/PLAN.md`)
- [x] Réponses aux questions ouvertes (Android + iOS, usage perso, Winamax, mode réussite, charte proposée)
- [x] Choix du backend : pas de Supabase ni Firebase, JSON statiques publiés par le job
- [ ] Validation de la charte proposée (thème sombre « patinoire de nuit »)
- [x] Projet Flutter créé (FVM 3.41.4, Android `fr.hugues.prono_hockey`, iOS `fr.hugues.prono-hockey` car iOS refuse le `_`, iOS 15 minimum), `pubspec.yaml` aligné sur MemoryGift
- [x] Socle `lib/core/` : thème (`AppColors`, `AppRadius`, `AppButton`, typo), failures, `ErrorView` / `ErrorPage`, toasts, `AppSkeletonizer` + `SkeletonLoading`, `AppLoader`, slang `fr`
- [x] `uv` installé (Python 3.12 géré par uv, sans toucher au Python système), `backend/pyproject.toml`, `pytest` qui tourne
- [ ] Vérifier les règles Winamax : 1N2 hockey sur 60 min, pari buteur avec ou sans prolongation

## Phase 0 — Données NHL

- [x] Base SQLite du job derrière l'interface `storage/` (tables `teams`, `players`, `games`, `goals`, `shots`, `player_game_stats`, `goalie_game_stats`), migrations via `PRAGMA user_version`
- [x] Client API NHL : calendrier, play-by-play, boxscore, score par période (retry avec backoff, débit limité, cache disque gzip des matchs terminés)
- [x] `features/regulation_score.py` : score à 60 min, buts en cage vide et buts à 6 contre 5 gardien retiré, contrôle de cohérence avec le score final (tests sur matchs réels : REG, OT, SO, but cage vide en 3e)
- [x] Tous les tirs (cadrés, ratés, bloqués) stockés avec coordonnées et situation, pour le xG maison
- [x] Chargement de 5 saisons d'historique en base (2021-22 à 2025-26 + saison en cours : 7 582 matchs, 0 anomalie)
- [x] Contrôle : score à 60 min juste sur 50 matchs comparés au score par période publié par la NHL (`docs/checks/regulation_score_50.md`, liens nhl.com pour vérifier à la main)

Passage : 50/50 matchs justes ✅.

## Phase 1 — Modèle 1N2 NHL

- [x] Modèle naïf (fréquences 1/N/2 des 2 dernières années) : la référence à battre
- [x] Moteur de backtest walk-forward (`backtest/walk_forward.py`) + métriques (log loss, Brier, réussite, calibration) + rapport
- [x] Elo (résultat à 60 min) + régression logistique ordonnée
- [x] Poisson pondéré dans le temps : attaque / défense / avantage glace, hors cage vide, retour vers la moyenne (ridge + report de saison)
- [x] Mélange buts / xG : xG maison (régression logistique sur distance, angle, type de tir, rebond, situation), entraîné sur 2021-22 seulement
- [x] Ajustement gardien titulaire : GSAx par tir ramené vers 0, écart au gardien habituel, coefficient estimé sur les vrais buts (pas sur le xG)
- [x] Ajustement repos (back-to-back, 3 jours de repos et plus)
- [x] Glace neutre (`neutral_site`) : pas d'avantage glace
- [x] Correction du nul : inflation de la diagonale du Poisson (+45 %) + ρ Dixon-Coles, réglés au backtest (l'isotone ne faisait pas mieux)
- [x] Assemblage Poisson / Elo (w = 0,8 réglé au backtest) ; calibration finale testée puis désactivée car elle dégradait les probabilités
- [x] Règles de décision (`decision/rules.py`) : favori net, favori léger, match serré, double chance sûre, désaccord des modèles
- [x] Réglage des paramètres sur 2022-23 à 2024-25, validation sur 2025-26 jamais vue (`backend/params/nhl_v1.json`)
- [x] Rapport de backtest publié dans `docs/backtests/v1.md`

Passage : log loss meilleure que le naïf ✅ (validation 1,0686 contre 1,0859) et calibration dans la marge du hasard ✅ (3,1 pts observés, 3,0 attendus pour un modèle parfait, seuil 95 % à 3,7).

## Phase 2 — Job quotidien et app minimale

- [x] Dépôt GitHub créé : `huguesleger/prono_hockey`, public (GitHub Pages gratuit, aucun secret dans le code). JSON publiés sur GitHub Pages (source « GitHub Actions » activée) : https://huguesleger.github.io/prono_hockey/
- [x] `jobs/daily.py` : nouveaux résultats NHL et Magnus, pronostics des 3 prochains jours, publication des JSON. Testé en vrai le 22/12 (11 matchs NHL prédits, en 18 s)
- [x] `.github/workflows/daily.yml` (toutes les heures à la 17e minute, publication sur GitHub Pages) : premier passage réussi le 23/12 (11 matchs NHL, 22 gardiens annoncés, JSON en ligne)
- [x] Persistance de la base SQLite entre deux passages : base gzip dans la release `store`, amorcée avec la base locale (le chargement complet dépasse la limite de 90 min du workflow), relue puis réécrite par le passage du 23/12
- [x] Gardiens annoncés, alignements prévus et blessés NHL : lus sur Daily Faceoff (`ingest/dfo_*`), tables `goalie_reports` et `lineup_reports` jamais écrasées. Gardien « Confirmed » ou « Likely » utilisé par le modèle (affiché « confirmé » seulement si Confirmed) ; sinon, ou si le site est indisponible, gardien prévu par la rotation
- [x] Table `predictions` (migration 002) : une ligne par passage, jamais écrasée ; la prédiction officielle est la dernière calculée avant le coup d'envoi (testé). Les buteurs auront leur table en phase 3
- [x] Publication de `upcoming.json` (aujourd'hui et demain, heure de Paris) et `performance.json` (7 jours, 30 jours, saison, par confiance, historique 30 jours) avec `schema_version` 1, contrat testé côté Python et côté Dart sur un vrai fichier publié
- [x] App : `matches/data` (lecture HTTP, DTO, mapper vers `Option`, refus d'un `schema_version` inconnu)
- [x] App : écran Aujourd'hui / Demain (onglets, filtre ligue, cartes match, barre 1/N/2 en %, prono, badge confiance, double chance, badges « gardien non confirmé » et « données limitées », mention de la nuit, tri par confiance). Vérifié sur simulateur iOS
- [x] App : écran Détail du match (probas, scores probables, buts attendus, gardiens, facteurs, avis Poisson / Elo, résultat). Vérifié sur simulateur iOS
- [x] App : cache local (dernier `upcoming.json` relu sans réseau, mention « hors ligne ») et pull-to-refresh
- [x] Tests Cubit (`bloc_test`), repository, regroupement par jour, widgets carte et écran (15 tests app, 51 tests backend)

Passage : l'app affiche les pronostics NHL du jour 7 jours de suite sans intervention. Pas encore mesurable : il faut le dépôt GitHub et le workflow en marche.

## Phase 3 — Buteurs NHL

- [x] Rythme par joueur, buts hors cage vide + ixG, retour bayésien vers la moyenne du poste (toutes situations : pas de temps de jeu en PP dans les données NHL)
- [x] TOI prévu (10 derniers matchs pondérés)
- [x] Joueurs alignés probables : effectif du dernier match
- [x] Alignement des buteurs : celui prévu par Daily Faceoff (12 patineurs reconnus au moins), sinon le dernier match moins les blessés
- [x] Probabilités buteurs + backtest de calibration (`docs/backtests/scorers_v1.md`)
- [x] Buteurs dans le job (table `scorer_predictions`, jamais écrasée) et dans le JSON (`scorers`, avec `scored` une fois le match joué)
- [x] Buteurs sur la carte (2) et dans le détail (5)
- [x] Écran Sélection du jour (confiance haute + buteurs ≥ 40 %), barre de navigation en bas
- [ ] Confirmer dans l'app Winamax que le pari buteur compte la prolongation

Passage : les joueurs annoncés à 40 % marquent dans 37 à 43 % des cas sur la saison de validation. **Atteint : 40,2 % (338 paris, annoncé 42,1 %).**

## Phase 4 — Ligue Magnus

- [x] Source de données : pas besoin d'API-Hockey. liguemagnus.com expose un service JSON (calendrier, résultats, type de fin de match `S` / `PRL` / `TAB`) et chaque page de match embarque buts, tirs cadrés, gardiens et joueurs sur la glace. Conditions d'utilisation relues : rien n'interdit un usage perso à faible débit
- [x] Lecteur Magnus isolé (`ingest/magnus_client.py`, `ingest/magnus_parse.py`) et testé sur des matchs réels (temps réglementaire, prolongation, tirs au but)
- [x] Historique 2021-22 à 2025-26 + saison en cours, phases finales et poules de maintien comprises : 1 705 matchs, 0 anomalie (score à 60 min cohérent avec le score final et le type de fin de match)
- [x] Même pipeline que la NHL : forces sur les buts seuls (pas de coordonnées de tirs donc pas de xG), gardien jugé sur les arrêts au-dessus de la moyenne, retour vers la moyenne plus fort (ridge 10, demi-vie 365 jours)
- [x] Backtest Magnus (`docs/backtests/magnus_v1.md`, paramètres `backend/params/magnus_v1.json`)
- [x] Badge « données limitées » dans l'app

Passage : le modèle Magnus bat le naïf en log loss ✅ (validation 0,9603 contre 1,0426). Calibration : dans la marge du hasard sur le réglage et la saison en cours, juste au-dessus en 2025-26 (7,7 pts pour un seuil de 7,6), à cause d'une saison à 20 % de nuls au lieu de 17 %. À surveiller.

## Phase 6 — DEL (Allemagne)

- [x] Source : stockage JSON public du site officiel, mentions légales penny-del.org (usage privé et non commercial). Suisse et KHL écartées (voir journal)
- [x] Lecteur DEL isolé (`ingest/del_client.py`, `ingest/del_parse.py`) et testé (temps réglementaire, prolongation, tirs au but, cage vide, gardiens titulaires)
- [x] Historique DEL chargé (5 saisons + saison en cours) : 2 327 matchs terminés depuis 2021-22, aucune anomalie de score
- [x] Réglage et backtest DEL (`docs/backtests/del_v1.md`, `backend/params/del_v1.json`) : validation 0,9623 contre 1,0165 pour le naïf, 56,9 % de bons pronos, calibration dans la marge du hasard
- [x] DEL dans le job quotidien et dans le JSON publié (7 matchs prédits le 23/12)
- [x] DEL dans l'app : filtre, réglages (suivie par défaut), écran Performance, badge « données limitées »

- [x] Buteurs Magnus et DEL (`docs/backtests/magnus_scorers_v1.md`, `del_scorers_v1.md`) : rythme de buts par match faute de temps de glace et de xG. Validation 2025-26, log loss 0,388 contre 0,407 (Magnus) et 0,390 contre 0,410 (DEL) pour le naïf ; sélection ≥ 40 % réussie à 40,9 % (Magnus) et 38,0 % (DEL, un peu trop optimiste en haut de l'échelle, à surveiller)

## Phase 5 — Améliorations et mode valeur

- [ ] Cotes bookmakers (API de cotes) et comparaison de nos probas aux cotes de clôture
- [ ] Mode valeur (proba × cote > seuil, réglé au backtest) + ROI simulé
- [x] Absences : gardien annoncé et blessés (voir phase 2 et 3)
- [x] Unités spéciales (forces en supériorité et en infériorité numérique) : testées, elles ne battent pas v1, donc non retenues (voir journal)
- [x] Écran Performance complet (7 j / 30 j / saison, par confiance, buteurs, calibration, historique ✅ / ❌) + alerte de dérive
- [x] Saison en cours complétée par les pronostics rejoués du backtest (table `replay_predictions`, marqués « rejoué »)
- [x] Écran Réglages : ligues suivies, confiance minimale, mise max par jour, suivi des paris (mode valeur grisé en attendant les cotes)
- [x] Suivi des paris stocké sur le téléphone, réglé automatiquement sur le résultat à 60 min (et `scored` pour les buteurs)

## Journal des décisions

- 2026-12-22 : Cubit + fpdart à la place de Riverpod / freezed / drift (cohérence avec MemoryGift).
- 2026-12-22 : Android + iOS, usage perso, `fr.hugues.prono_hockey`, bookmaker Winamax, mode réussite par défaut.
- 2026-12-22 : pas de notifications, donc pas de Firebase.
- 2026-12-22 : pas de Supabase. Le job Python garde son historique en SQLite et publie des JSON statiques ; l'app lit ces JSON et stocke les paris en local.
- 2026-12-22 : Python 3.12 via `uv` (le Python 3.9 du système est trop ancien pour numpy / pandas / statsmodels récents).
- 2026-12-22 : critère de calibration de la phase 1 remplacé. « Écart < 3 points » n'est pas mesurable sur une saison (un modèle parfait donne déjà ~3 points par hasard sur 1 400 matchs) : on exige un écart dans la marge du hasard, testée par simulation.
- 2026-12-22 : modèle v1 retenu. Résultats hors échantillon : réussite 1N2 de 43 % (2025-26, saison atypique avec 25 % de nuls) à 48 % ; double chance 68 à 70 % ; confiance haute 57 à 59 % ; double chance sûre 82 à 83 %.
- 2026-12-22 : Ligue Magnus lue directement sur liguemagnus.com (JSON du site), API-Hockey abandonnée : plus de compte ni de quota. Équipes identifiées par `structure.id` du club.
- 2026-12-22 : modèle Magnus v1 retenu. Hors échantillon : réussite 1N2 de 55 à 59 % ; double chance 75 à 77 % ; confiance haute 64 à 67 % ; double chance sûre 81 à 92 %. La Magnus est plus prévisible que la NHL (écarts entre clubs plus grands, 17 % de nuls au lieu de 22 %).
- 2026-12-22 : JSON publiés sur GitHub Pages par le workflow ; la base SQLite du job voyage entre deux passages comme pièce jointe d'une release GitHub (pas de commit de données). À confirmer quand le dépôt existe.
- 2026-12-22 : en attendant une source fiable des gardiens annoncés, le titulaire est prévu par la rotation récente et toujours affiché « probable ».
- 2026-12-23 : modèle buteurs v1 retenu (demi-vie 365 j, prior 100 min, poids buts/ixG 0,5, exposant équipe 1,0). Joueurs annoncés ≥ 40 % : 40,2 % de réussite en 2025-26 (2,5 par soir), 45,4 % sur la saison en cours. Log loss 0,392 contre 0,412 pour la moyenne du poste.
- 2026-12-23 : règle Winamax des buteurs non trouvée dans une source officielle ; hypothèse : prolongation comprise, tirs au but exclus (`include_overtime`, réglable). À vérifier dans l'app Winamax.
- 2026-12-23 : le backtest buteurs connaît l'alignement réel ; en production l'alignement est celui du dernier match (un blessé ou un joueur rappelé peut apparaître à tort).
- 2026-12-23 : l'écran Performance complète la saison en cours avec les pronostics rejoués du backtest walk-forward (hors échantillon, mais avec le vrai gardien titulaire), signalés « rejoué ». Les prédictions réelles du job les remplacent match par match.
- 2026-12-23 : alerte de dérive sur les 100 derniers matchs quand l'écart entre réussite annoncée et réalisée dépasse 5 points **et** 2 écarts-types (sur 100 matchs, 5 points restent dans le bruit une fois sur trois : sans ce second critère l'alerte sonnerait pour rien).
- 2026-12-23 : formatage Dart à 120 colonnes (`formatter: page_width: 120`), comme MemoryGift.
- 2026-12-23 : gardiens annoncés, alignements et blessés NHL lus sur Daily Faceoff (choix de l'utilisateur). Le site ne publie pas de conditions d'utilisation et son robots.txt autorise ces pages : zone grise assumée, une page par seconde, environ 33 pages par passage. ESPN écarté : ses conditions interdisent la lecture par script. Le 23/12, la rotation se trompait sur 7 des 21 gardiens annoncés.
- 2026-12-23 : unités spéciales testées sur les saisons de réglage, puis écartées. Log loss Poisson NHL v1 1,02980 ; avec des variables supériorité/infériorité ajoutées, 1,03016 au mieux (coefficients négatifs : double comptage avec la force d'attaque, qui contient déjà ces buts) ; avec un modèle séparé égalité + supériorité, 1,02976 au mieux. Magnus (buts en supériorité lus dans la table des buts, les tirs n'ont pas la situation) : 0,90363 contre 0,90357 au mieux. Gains de l'ordre de 0,00005, dans le bruit : rien en production, code retiré.
- 2026-12-23 : le passage programmé de 09:00 n'a jamais été lancé par GitHub (les tâches programmées à l'heure pile sont retardées ou abandonnées quand GitHub est chargé). Le job tourne maintenant toutes les heures à la 17e minute : un passage perdu ne coûte qu'une heure. Minutes gratuites (dépôt public), une trentaine de pages Daily Faceoff par passage.
- 2026-12-23 : le détail du match affiche le score le plus probable par issue (victoire domicile, nul, victoire extérieur) au lieu du score exact le plus probable, qui était toujours un nul. Ce n'était pas une erreur de calcul : sur 6 181 matchs NHL, les nuls 3-3 (7,3 %) et 2-2 (6,9 %) sont les scores exacts les plus fréquents à 60 min, devant 3-2 (3,2 %), et le modèle les reproduit (6,4 % et 6,9 %). Champ `scores_by_outcome` ajouté au JSON (facultatif : absent des pronostics enregistrés avant ce changement).
- 2026-12-23 : ajout de la DEL. KHL écartée : khl.ru refuse toute lecture par script (403, même sur robots.txt), pas d'API publique. National League suisse écartée : l'API de la fédération (data.sihf.ch) répond « Public access to this API is not allowed » depuis fin novembre 2026, il faut demander une clé à support@sihf.ch. La DEL lit le stockage JSON public qui alimente le site officiel ; mentions légales penny-del.org : usage privé et non commercial autorisé, reproduction et diffusion soumises à accord écrit. On publie des pronostics calculés et des résultats, pas les pages DEL.
- 2026-12-23 : autres ligues vérifiées. Liiga (Finlande) : API du site accessible sans clé, mais ses conditions (liiga.fi, « Käyttöehdot », § 5) réservent les statistiques et exigent un accord écrit pour tout usage dans un service ouvert au public ; nos JSON sont publics, donc mise de côté (reprise possible avec leur accord). SHL (Suède) : pas d'API officielle, détail des matchs seulement depuis 2023-24, trop court pour régler et valider. Extraliga tchèque : hokej.cz refuse tout accès automatique (403), écartée comme la KHL.
- 2026-12-23 : la DEL marque « shooting » aussi les tirs de pénalité accordés pendant le match ; seuls les buts de la séance de tirs au but sont exclus (51 matchs sur 2 327 étaient faux avant la correction).
