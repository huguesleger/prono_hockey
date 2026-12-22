# Prono Hockey — plan produit, algo et technique

21 déc. 2026 · @hugues

## Vision et périmètre

L’app affiche chaque jour les matchs NHL et Ligue Magnus du jour et du lendemain, avec pour chacun une probabilité 1 / N / 2 sur le temps réglementaire (60 minutes), un pronostic, un niveau de confiance et les buteurs les plus probables.

**Ce que l’app fait**

- Récupère gratuitement le calendrier, les résultats et les stats des deux ligues.
- Calcule pour chaque match : P(victoire domicile en 60 min), P(nul après 60 min), P(victoire extérieur en 60 min), et le score le plus probable.
- Donne un pronostic (1, N ou 2) et une double chance (1N, N2 ou 12) quand elle est plus sûre.
- Classe les buteurs par probabilité de marquer au moins un but.
- Mesure en continu son propre taux de réussite.

**Limites à garder en tête**

- En NHL, environ 1 match sur 4 est à égalité après 60 minutes. Le nul n’est donc presque jamais l’issue la plus probable d’un match ; il faut une règle dédiée pour le pronostiquer (section Algorithme).
- Sur le 1N2 en 60 minutes, un bon modèle devrait viser environ 50 % de bons pronostics. Sur la double chance, plutôt 70 à 80 %. Ces chiffres sont des ordres de grandeur, le backtest donnera les vrais.
- Les données Ligue Magnus sont plus pauvres que celles de la NHL : les prédictions y seront moins fiables.
- L’app aide à décider, elle ne garantit rien. Un champ « mise max » dans les paramètres est prévu.

## Sources de données

La NHL se récupère entièrement via son API publique sans clé ; la Ligue Magnus combine API-Hockey (offre gratuite) et une lecture du site liguemagnus.com pour les stats joueurs.

| Besoin | NHL | Ligue Magnus |
| --- | --- | --- |
| Calendrier | `api-web.nhle.com/v1/schedule/{date}` | API-Hockey `/games?league=&season=` |
| Résultats + score par période | `/v1/gamecenter/{id}/boxscore` et `/play-by-play` | API-Hockey `/games` (scores par période, à vérifier) |
| Classement | `/v1/standings/now` | API-Hockey `/standings` |
| Stats équipe | `api.nhle.com/stats/rest/en/team/summary` | Calculées à partir des matchs stockés |
| Stats joueurs | `/v1/player/{id}/game-log/{saison}/2` + `stats/rest/en/skater/summary` | Pages stats de liguemagnus.com (lecture HTML) |
| Gardiens | `stats/rest/en/goalie/summary` | liguemagnus.com |
| Effectif | `/v1/roster/{équipe}/current` | liguemagnus.com |
| Historique pour l’entraînement | 5 saisons et plus | 2 à 3 saisons via API-Hockey |
| Coût | Gratuit, sans clé | Gratuit, 100 requêtes par jour |

**Règles de collecte**

- Le score du temps réglementaire se calcule depuis le play-by-play : somme des buts des périodes 1 à 3. Ne jamais déduire le résultat 1N2 du score final.
- Marquer les buts dans une cage vide (champ `situationCode` du play-by-play) : ils servent au modèle (section Algorithme).
- Tout est mis en cache en base. L’app Flutter n’appelle jamais les API sportives directement, seulement notre backend.
- Quota API-Hockey : un appel calendrier par jour, un appel résultats par soir de match. Largement sous les 100.
- Le lecteur HTML de liguemagnus.com est isolé dans un module : s’il casse, seul le modèle buteurs Magnus est dégradé.
- Ne pas utiliser l’API EliteProspects : ses conditions interdisent l’usage pour les paris.
- Optionnel en phase 5 : une API de cotes (par exemple The Odds API, offre gratuite à vérifier) pour comparer nos probabilités aux bookmakers.

Référence des endpoints NHL : [NHL-API-Reference](https://github.com/Zmalski/NHL-API-Reference). API-Hockey : [api-sports.io/sports/hockey](https://api-sports.io/sports/hockey).

## Algorithme 1N2 sur le temps réglementaire

Le modèle prédit le nombre de buts de chaque équipe en 60 minutes, en déduit la probabilité de chaque score, puis la somme en P(1), P(N), P(2). Ce choix donne naturellement la probabilité du nul et le score le plus probable, et il sert aussi de base au modèle buteurs.

### Étape 1 — Forces d’attaque et de défense

Chaque équipe reçoit une force d’attaque et une force de défense, plus un avantage glace commun. On les estime par une régression de Poisson pondérée sur les buts marqués en 60 minutes, hors buts dans une cage vide.

```latex
\lambda_{dom} = \exp(\mu + h + att_{dom} - def_{ext} + \beta \cdot x_{dom})
\qquad
\lambda_{ext} = \exp(\mu + att_{ext} - def_{dom} + \beta \cdot x_{ext})
```

- μ : niveau moyen de buts de la ligue ; h : avantage glace ; x : ajustements du match (étape 2).
- Pondération temporelle : poids = exp(−ξ × jours écoulés). ξ est ajusté au backtest (point de départ : demi-vie de 60 jours).
- Début de saison : chaque force repart de 70 % de sa valeur de fin de saison précédente, ramenée vers la moyenne pour le reste.
- NHL : on mélange buts réels et buts attendus (xG). Les xG sont plus stables. Pondération de départ 60 % xG / 40 % buts, ajustée au backtest.
- xG maison : régression logistique sur les tirs du play-by-play (distance, angle, type de tir, rebond, supériorité numérique). Phase 2, pas indispensable au premier modèle.
- Ligue Magnus : buts uniquement, avec un retour vers la moyenne plus fort (12 équipes, 44 matchs de saison régulière : peu de données).

### Étape 2 — Ajustements du match

Ces facteurs entrent dans x. Leurs coefficients β sont appris par la régression, jamais fixés à la main.

- **Gardien titulaire** : écart entre son efficacité (buts sauvés au-dessus des attentes par 60 min, ou % d’arrêts ramené vers la moyenne) et celle du gardien habituel de l’équipe. C’est le facteur le plus important en hockey.
- **Repos** : deuxième match en deux soirs, jours de repos, nombre de matchs sur les 7 derniers jours.
- **Absences** (phase 2) : contribution des joueurs blessés ou absents, mesurée en points par 60 minutes × temps de glace habituel.
- **Unités spéciales** (phase 2) : supériorité et infériorité numérique de chaque équipe face à la discipline de l’adversaire.
- Pas de facteur « forme » séparé : la pondération temporelle le couvre déjà. L’ajouter compterait deux fois la même chose.

### Étape 3 — Des buts aux probabilités 1N2

On calcule la probabilité de chaque score de 0-0 à 10-10, puis on somme : P(1) = scores où le domicile mène, P(N) = scores à égalité, P(2) = le reste.

Deux corrections sont nécessaires, car un Poisson simple se trompe sur le nul :

- **Fin de match** : l’équipe menée d’un but retire son gardien. Cela crée des égalisations tardives et des buts en cage vide. On corrige P(N) par une calibration apprise sur l’historique : P(N) corrigé = f(P(N) Poisson), avec f une régression isotone. P(1) et P(2) sont ensuite rééchelonnés pour que le total fasse 100 %.
- **Corrélation des scores** : paramètre ρ de type Dixon-Coles sur les scores faibles (0-0, 1-0, 0-1, 1-1), ajusté au backtest.
- Contrôle : sur une saison, la moyenne des P(N) prédites doit coller à la part réelle de nuls en 60 minutes (environ 1 match sur 4 en NHL, à mesurer pour la Magnus).

### Étape 4 — Deuxième avis et assemblage

Un modèle Elo indépendant donne un second avis. L’écart d’Elo (avantage glace inclus) passe dans une régression logistique ordonnée qui sort directement P(1), P(N), P(2).

```latex
P_{final} = w \cdot P_{Poisson} + (1 - w) \cdot P_{Elo}
```

- w est choisi au backtest en minimisant la log loss (départ : 0,7).
- Une calibration finale (température ou régression isotone) garantit qu’un « 60 % » se réalise bien 60 % du temps.
- Si les deux modèles sont en désaccord de plus de 10 points sur le favori, la confiance du match est abaissée.

### Étape 5 — Règle de décision, nul compris

Le nul n’est presque jamais l’issue la plus probable : même pour deux équipes égales, on obtient environ 37 % / 26 % / 37 %. Prendre simplement la probabilité maximale ne pronostiquerait donc jamais de nul. L’app propose deux modes, au choix dans les paramètres :

- **Mode réussite** (taux de bonnes réponses maximal) : pronostic = l’issue la plus probable. Le nul n’est jamais pronostiqué seul ; à la place, quand le match est serré, l’app propose la double chance (1N ou N2).
- **Mode valeur** (gain maximal sur la durée, nécessite les cotes) : un pari est proposé quand probabilité × cote > 1,05. Le nul ressort alors souvent, car sa cote (autour de 4) est fréquemment trop haute.

Règle d’affichage, seuils de départ à ajuster au backtest :

| Situation | Condition | Pronostic affiché | Confiance |
| --- | --- | --- | --- |
| Favori net | max(P1, P2) ≥ 50 % | 1 ou 2 | Haute |
| Favori léger | max(P1, P2) entre 42 et 50 % | 1 ou 2, et double chance proposée | Moyenne |
| Match serré | P(N) ≥ 26 % et écart P1/P2 ≤ 6 points | N possible, double chance conseillée | Faible |
| Double chance sûre | P(favori) + P(N) ≥ 75 % | 1N ou N2 | Haute |
| Désaccord des modèles | écart Poisson / Elo > 10 points | Inchangé | Abaissée d’un cran |

Chaque pronostic affiche aussi le score le plus probable, à titre indicatif seulement : sa probabilité dépasse rarement 12 %.

## Algorithme buteurs

La probabilité qu’un joueur marque au moins un but se déduit de son nombre de buts attendu dans le match, lui-même tiré de son rythme personnel et des buts attendus de son équipe (étape 1 du modèle 1N2).

```latex
P(\text{marque} \ge 1) = 1 - e^{-\lambda_{joueur}}
\qquad
\lambda_{joueur} = r_{joueur} \times \frac{TOI_{prévu}}{60} \times \frac{\lambda_{équipe}}{\bar{\lambda}_{équipe}} \times g_{adverse}
```

- **r (rythme)** : buts par 60 minutes à 5 contre 5 et en supériorité numérique, calculés séparément. En NHL, mélanger buts réels et buts attendus individuels (ixG), car la réussite au tir varie beaucoup d’une saison à l’autre.
- **Retour vers la moyenne** : un joueur avec peu de matchs est tiré vers la moyenne de son poste (attaquant ou défenseur). Méthode bayésienne : r = (buts + k × moyenne du poste) / (temps joué + k), k ajusté au backtest.
- **TOI prévu** : moyenne pondérée des 10 derniers matchs, séparée entre 5 contre 5 et supériorité numérique. Un joueur qui monte sur la première ligne ou la première unité de supériorité voit son TOI augmenter.
- **λ équipe / moyenne** : si l’équipe doit marquer plus que d’habitude ce soir, tous ses joueurs en profitent.
- **g adverse** : force du gardien adverse (déjà présente dans λ équipe, ne pas la compter deux fois : g = 1 si le gardien est dans le modèle d’équipe).
- **Joueurs alignés** : la NHL ne publie pas l’alignement avant le match. Prendre l’effectif du dernier match, retirer les blessés connus. Phase 2 : lire les lignes probables sur un site spécialisé.
- **Prolongation** : vérifier si le pari « buteur » de ton bookmaker compte la prolongation. Si oui, ajouter la part de prolongation au λ du joueur.
- **Affichage** : top 5 par match, avec la probabilité en %. Une sélection « buteurs du jour » ne garde que les joueurs au-dessus de 40 %, souvent une poignée chaque soir.
- **Magnus** : même formule, avec des rythmes calculés depuis les stats de liguemagnus.com (buts et matchs joués, sans temps de glace). Fiabilité plus faible, signalée dans l’app.

## Validation et objectifs chiffrés

Aucun réglage ne passe en production sans avoir battu la version précédente sur un backtest « match par match » : le modèle ne voit jamais un match avant de le prédire.

**Méthode**

1. Charger 5 saisons NHL (et 2 à 3 saisons Magnus).
2. Pour chaque journée, entraîner sur les matchs passés uniquement, prédire la journée, comparer au résultat réel en 60 minutes.
3. Ajuster les paramètres (ξ, w, ρ, k, seuils) sur les saisons les plus anciennes, puis valider sur la dernière saison complète, jamais vue pendant le réglage.
4. Rejouer le backtest à chaque changement de modèle. Chaque version du modèle a un numéro, stocké avec chaque prédiction.

**Métriques suivies**

| Métrique | Ce qu’elle mesure | Référence à battre |
| --- | --- | --- |
| Log loss 1N2 | Qualité des probabilités | Modèle naïf : fréquences historiques 1/N/2 avec avantage glace |
| Brier score | Idem, plus lisible | Modèle naïf |
| Taux de réussite 1N2 | Pronostic juste | Toujours parier sur l’équipe à domicile |
| Taux de réussite double chance | Pari sûr juste | Double chance sur le domicile |
| Courbe de calibration | Un 60 % se réalise-t-il 60 % du temps ? | Écart moyen < 3 points |
| Taux de réussite buteurs > 40 % | Fiabilité des buteurs sélectionnés | Probabilité moyenne annoncée |
| ROI simulé (si cotes) | Gain en mode valeur | 0 % (ne pas perdre) |

**Ordres de grandeur attendus (NHL)**, à confirmer par le backtest : environ 50 % de bons pronostics en 1N2 sur 60 minutes, 70 à 80 % sur les doubles chances proposées, autour de 60 % sur le vainqueur final si on l’affiche un jour. La Ligue Magnus sera probablement un peu en dessous, faute de données.

**En production** : l’écran Performance recalcule ces métriques chaque matin sur les matchs terminés. Si la calibration dérive de plus de 5 points sur 100 matchs, une alerte s’affiche.

## Architecture technique

Un job Python planifié récupère les données, calcule les pronostics et les publie dans Supabase ; l’app Flutter se contente de lire. Les calculs lourds, la clé API-Hockey et le quota restent côté serveur, et tous les écrans voient les mêmes pronostics.

*Diagram: Le job Python calcule tout, l’app Flutter ne fait que lire (architecture · 3 sources, 1 job, 1 base, 1 app)*

API NHL · gratuite, sans clé\
API-Hockey · Magnus, 100 req./jour\
liguemagnus.com · stats joueurs Magnus\
Job Python · GitHub Actions, 4×/jour\
Collecte + cache\
Modèles 1N2 + buteurs\
Publication\
Supabase · Postgres + API\
Firebase · notifications\
App Flutter · lit Supabase · reçoit les push

Le job tourne sur GitHub Actions (gratuit), sans serveur à maintenir. Supabase (offre gratuite) stocke tout et expose une API que l’app lit directement.

**Planning du job (heure de Paris)**

| Heure | Tâche |
| --- | --- |
| 09:00 | Résultats de la veille et de la nuit, mise à jour des forces et des métriques |
| 09:30 | Pronostics des matchs Magnus du jour et NHL de la nuit suivante, push « pronos du jour » |
| 18:00 | Rafraîchissement : gardiens NHL annoncés, blessés, compositions Magnus |
| 23:30 | Dernier rafraîchissement NHL avant les premiers matchs (vers 01:00) |

Attention : le cron de GitHub Actions est en UTC et peut partir avec quelques minutes de retard. Prévoir le passage à l’heure d’été.

**Stack backend**

- Python 3.12, `httpx`, `pandas`, `numpy`, `scipy`.
- `statsmodels` : régression de Poisson (GLM) et logistique ordonnée (`OrderedModel`).
- `scikit-learn` : calibration (`IsotonicRegression`), xG (`LogisticRegression`).
- `beautifulsoup4` pour liguemagnus.com, `pydantic` pour les schémas, `supabase` pour l’écriture, `firebase-admin` pour les push, `pytest` pour les tests.

**Structure du dépôt backend**

```
backend/
  ingest/      nhl.py, magnus_apihockey.py, magnus_site.py
  features/    regulation_score.py, rest.py, goalies.py, player_rates.py
  models/      poisson.py, elo.py, ensemble.py, calibration.py, scorers.py, xg.py
  decision/    rules.py (seuils, modes réussite / valeur)
  backtest/    walk_forward.py, metrics.py, report.py
  publish/     supabase_writer.py, notify.py
  jobs/        daily.py (point d'entrée du cron)
  tests/
.github/workflows/daily.yml
```

## Modèle de données (Supabase / Postgres)

Dix tables, dont une optionnelle, suffisent : les données brutes, les forces calculées, les pronostics versionnés et le suivi des paris. L’app ne lit que les vues `v_matchs_a_venir` et `v_performance`.

| Table | Colonnes principales | Rôle |
| --- | --- | --- |
| `leagues` | id, code (`NHL`, `MAGNUS`), saison\_courante | Les deux ligues |
| `teams` | id, league\_id, ext\_id, nom, abrev, logo\_url | Équipes, avec l’identifiant de la source |
| `players` | id, team\_id, ext\_id, nom, poste, actif | Joueurs |
| `games` | id, league\_id, ext\_id, date\_heure\_utc, dom\_id, ext\_id\_equipe, statut, buts\_dom\_60, buts\_ext\_60, buts\_dom\_final, buts\_ext\_final, fin (`REG`, `OT`, `SO`), buts\_cage\_vide\_dom, buts\_cage\_vide\_ext | Matchs ; les scores à 60 min sont la vérité pour le 1N2 |
| `player_game_stats` | game\_id, player\_id, buts, tirs, ixg, toi\_5v5, toi\_pp | Stats joueur par match |
| `goalie_game_stats` | game\_id, player\_id, titulaire, tirs\_contre, arrets, xg\_contre | Stats gardien par match |
| `team_ratings` | team\_id, date, attaque, defense, elo, version\_modele | Forces calculées chaque jour |
| `predictions` | game\_id, version\_modele, calcule\_le, p1, pn, p2, lambda\_dom, lambda\_ext, score\_probable, prono, double\_chance, confiance, gardien\_dom\_id, gardien\_ext\_id | Un pronostic par match et par passage du job ; l’app affiche le plus récent |
| `scorer_predictions` | game\_id, player\_id, version\_modele, p\_but, rang | Buteurs probables |
| `bets` (optionnel) | id, game\_id, type, choix, cote, mise, resultat | Paris que tu saisis, pour suivre tes gains |

Règles :

- Ne jamais écraser une prédiction : chaque passage du job ajoute une ligne. On garde ainsi la trace de ce que l’app affichait avant le match.
- La prédiction « officielle » d’un match (celle comptée dans les stats de performance) est la dernière calculée avant le coup d’envoi.
- Lecture publique en lecture seule pour l’app (règles RLS Supabase) ; écriture réservée à la clé de service du job.

## App Flutter

L’app tient en cinq écrans et lit tout depuis Supabase ; aucune logique de pronostic n’est côté Flutter, seulement l’affichage, les filtres et le suivi des paris.

**Écrans**

1. **Aujourd’hui / Demain** (accueil) : deux onglets, filtre NHL / Magnus / les deux. Une carte par match : logos, heure française, barre 1 / N / 2 en %, pronostic, badge de confiance, double chance si proposée, top 2 buteurs. Tri par confiance décroissante.
2. **Détail du match** : les trois probabilités, le score le plus probable et ses 5 voisins, les buts attendus de chaque équipe, les gardiens retenus (confirmé ou probable), les facteurs (repos, absences), l’avis Poisson et l’avis Elo, le top 5 buteurs avec leur %.
3. **Sélection du jour** : les paris « confiance haute » du jour et les buteurs au-dessus de 40 %, prêts à jouer.
4. **Performance** : taux de réussite 1N2 et double chance sur 7 jours, 30 jours et la saison ; courbe de calibration ; historique des pronostics avec ✅ / ❌.
5. **Paramètres** : mode réussite ou valeur, ligues suivies, seuils de confiance, heure de la notification, mise max par jour, suivi des paris (optionnel).

**Packages**

| Besoin | Package |
| --- | --- |
| État | `flutter_riverpod` + `riverpod_annotation` |
| Navigation | `go_router` |
| Données | `supabase_flutter` |
| Modèles immuables | `freezed` + `json_serializable` |
| Cache hors ligne | `drift` (ou `hive_ce` pour plus simple) |
| Notifications | `firebase_messaging` + `flutter_local_notifications` |
| Graphiques (calibration, perf) | `fl_chart` |
| Dates et fuseaux | `intl` + `timezone` |
| Logos SVG NHL | `flutter_svg` + `cached_network_image` |

**Structure (par fonctionnalité)**

```
lib/
  core/          theme/, router.dart, supabase_client.dart, formatters.dart
  features/
    matches/     data/ (repository, dto), domain/ (Match, Prediction, Scorer), presentation/ (today_screen, match_card, match_detail_screen)
    selection/   presentation/
    performance/ data/, presentation/ (calibration_chart)
    settings/    data/ (prefs), presentation/
    bets/        data/, presentation/        (optionnel)
  main.dart
```

**Règles d’affichage**

- Toujours afficher les probabilités, jamais seulement le pronostic : un 1 à 41 % et un 1 à 62 % ne méritent pas la même mise.
- Heure en fuseau Europe/Paris. Un match NHL à 01:00 apparaît dans « Demain » avec la mention « nuit de lundi à mardi ».
- Badge « gardien non confirmé » tant que le titulaire NHL n’est pas annoncé.
- Badge « données limitées » sur les matchs Magnus.
- Pull-to-refresh, et lecture du cache local si le réseau manque.

## Roadmap et checklist

Six phases, NHL d’abord : c’est là que les données sont riches, donc là qu’on valide l’algo avant d’ajouter la Magnus. Chaque phase se termine par un critère de passage.

### Phase 0 — Données NHL

- [ ] Projet Supabase + schéma des tables
- [ ] Client API NHL (calendrier, boxscore, play-by-play, joueurs, gardiens)
- [ ] Calcul du score à 60 min et des buts en cage vide depuis le play-by-play
- [ ] Chargement de 5 saisons d’historique

Passage : le score à 60 min est juste sur 50 matchs vérifiés à la main.

### Phase 1 — Modèle 1N2 NHL

- [ ] Elo + logistique ordonnée (modèle le plus simple, sert de référence)
- [ ] Poisson pondéré avec forces attaque / défense et avantage glace
- [ ] Ajustements gardien et repos
- [ ] Correction du nul (isotone) et ρ Dixon-Coles
- [ ] Assemblage et calibration finale
- [ ] Backtest « match par match » et rapport des métriques

Passage : log loss meilleure que le modèle naïf et calibration à moins de 3 points sur la saison de validation.

### Phase 2 — Job quotidien et app Flutter minimale

- [ ] `jobs/daily.py` + workflow GitHub Actions aux 4 horaires
- [ ] Écrans Aujourd’hui / Demain et Détail du match
- [ ] Règles de décision et badges de confiance
- [ ] Notification quotidienne

Passage : l’app affiche les pronostics NHL du jour pendant 7 jours sans intervention manuelle.

### Phase 3 — Buteurs NHL

- [ ] Rythmes joueurs avec retour vers la moyenne
- [ ] TOI prévu (5 contre 5 et supériorité)
- [ ] Probabilités buteurs + backtest
- [ ] Écran Sélection du jour

Passage : sur la saison de validation, les joueurs annoncés à 40 % marquent bien dans 37 à 43 % des cas.

### Phase 4 — Ligue Magnus

- [ ] Compte API-Hockey gratuit, vérifier la présence des scores par période
- [ ] Lecteur liguemagnus.com (stats joueurs et gardiens), isolé et testé
- [ ] Historique 2 à 3 saisons, même pipeline que la NHL avec un retour vers la moyenne plus fort
- [ ] Backtest Magnus et badge « données limitées »

Passage : le modèle Magnus bat le modèle naïf en log loss.

### Phase 5 — Améliorations

- [ ] xG maison depuis les tirs du play-by-play
- [ ] Absences et unités spéciales
- [ ] Cotes bookmakers et mode valeur
- [ ] Écran Performance complet et suivi des paris

**Questions ouvertes**

- Quel bookmaker utilises-tu ? Ses règles (prolongation incluse ou non pour les buteurs) changent le calcul.
- Mode par défaut : réussite ou valeur ?
- Utilisation perso uniquement, ou app publiée sur les stores ? Une app publiée demande de relire les conditions d’utilisation des sources.
