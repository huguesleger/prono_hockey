# Prono Hockey

Application Flutter qui affiche chaque jour les pronostics 1 / N / 2 sur le temps réglementaire (60 min) et les buteurs probables des matchs NHL, Ligue Magnus et DEL (Allemagne). Android et iOS, usage perso uniquement (pas de publication sur les stores), identifiant `fr.hugues.prono_hockey`. Gestion d'état avec `flutter_bloc` (Cubit), programmation fonctionnelle avec `fpdart`. Tous les calculs sont faits par un job Python (`backend/`) qui publie des fichiers JSON statiques ; l'app ne fait que les lire. Pas de Supabase, pas de Firebase, pas de notifications.

## Références

- Spécification : `docs/SPEC.md` (copie de « Prono Hockey — plan produit, algo et technique », 21 déc. 2026). C'est la référence pour l'algo, les données et les écrans.
- Plan de travail : `docs/PLAN.md`. Cocher chaque case (`[x]`) dès qu'une tâche est terminée et vérifiée, jamais avant.
- Écarts assumés avec la spec (ne pas les signaler comme des manques) :
  - Cubit + fpdart + `Equatable` à la place de Riverpod, freezed et drift, comme sur MemoryGift.
  - Pas de Supabase : le job publie des JSON statiques, l'historique du backend est un fichier SQLite géré par le job.
  - Pas de Firebase ni de notifications.
  - Le suivi des paris est stocké sur le téléphone uniquement.
- Bookmaker de référence : Winamax. Mode par défaut : réussite.

## Commandes

- Flutter est épinglé avec FVM (`.fvmrc`, Flutter 3.41.4) : toujours passer par `fvm flutter` / `fvm dart`.
- Analyse : `fvm flutter analyze --no-pub <chemins>` (`--no-pub` évite de modifier `pubspec.lock`).
- Tests app : `fvm flutter test <chemins>`.
- i18n : les textes sont dans `lib/features/<feature>/<feature>_fr.i18n.json`. Après modification, lancer `fvm dart run slang` pour régénérer `lib/core/i18n/translations*.g.dart`. Ne jamais éditer les fichiers `.g.dart` à la main.
- Backend : Python 3.12 géré par `uv` (installé via Homebrew), code dans `backend/src/prono/`. Toutes les commandes se lancent depuis `backend/` :
  - tests : `uv run pytest` ; lint et format : `uv run ruff check src tests` puis `uv run ruff format src tests` ;
  - historique NHL : `uv run python -m prono.jobs.load_history` (5 saisons + saison en cours, reprend là où il s'est arrêté) ;
  - historique Magnus : `uv run python -m prono.jobs.load_magnus` (idem) ;
  - historique DEL : `uv run python -m prono.jobs.load_del` (idem) ;
  - contrôle du score à 60 min : `uv run python -m prono.jobs.check_regulation` (écrit `docs/checks/regulation_score_50.md`) ;
  - réglage des paramètres : `uv run python -m prono.backtest.tune --league NHL|MAGNUS|DEL --version vN` (écrit `backend/params/<ligue>_vN.json`) ;
  - backtest et rapport : `uv run python -m prono.backtest.report --league NHL|MAGNUS|DEL --version vN` (écrit `docs/backtests/vN.md` ou `magnus_vN.md`, et enregistre les pronostics rejoués de la saison en cours dans `replay_predictions` pour l'écran Performance) ;
  - buteurs (réglage + rapport) : `uv run python -m prono.backtest.scorers --league NHL|MAGNUS|DEL --version vN` (`--skip-tune` pour garder les paramètres ; écrit `backend/params/<ligue>_scorers_vN.json` et `docs/backtests/scorers_vN.md` ou `<ligue>_scorers_vN.md`). Sans temps de glace ni xG (Magnus, DEL), le rythme est compté par match ;
  - job quotidien : `uv run python -m prono.jobs.daily` (`--skip-refresh` pour ne pas retélécharger les résultats), écrit `backend/data/public/upcoming.json` et `performance.json`.
- App en local : servir les JSON avec `python3 -m http.server 8000 --bind 127.0.0.1` depuis `backend/data/public`, l'app lit `http://localhost:8000` par défaut (`DATA_BASE_URL` sinon).
- iOS : cible minimale 15, simulateur sans `x86_64` (comme MemoryGift). Build simulateur : `fvm flutter build ios --simulator --debug`.
- Données du job dans `backend/data/` (jamais commité) : `history.sqlite` et le cache brut des réponses NHL (`raw/`, gzip), qui évite de retélécharger les matchs terminés.
- Entre deux passages du workflow, la base est gardée chiffrée (AES-256, `openssl enc -pbkdf2`) dans la release `store` du dépôt public `huguesleger/prono_hockey` (`history.sqlite.gz.enc`). La clé `STORE_KEY` est dans `backend/.env` et dans les secrets GitHub ; jamais de base en clair dans une release.
- Secrets (jeton de publication) : uniquement dans `backend/.env` (jamais commité) et dans les secrets GitHub Actions. L'app ne connaît que l'URL de base des JSON, passée par `--dart-define=DATA_BASE_URL=…` ; elle ne contient aucune clé.

## Architecture app

- Chaque fonctionnalité vit dans `lib/features/<feature>/`, découpée en trois couches :
  - `data/` : sources HTTP (JSON publiés) et locales (préférences, paris), DTO, mappers, implémentations des repositories.
  - `domain/` : entités et interfaces des repositories. Pas de `use_cases` sauf demande explicite.
  - `presentation/` : widgets Flutter et Cubits.
- L'app lit uniquement les fichiers publiés (`upcoming.json`, `performance.json`, `history/<date>.json`) et les garde en cache local pour le hors-ligne. Aucune logique de pronostic côté Flutter : seulement affichage, filtres, préférences et suivi des paris (stockés sur le téléphone).
- Les règles d'affichage (seuils, mode réussite / valeur) sont appliquées par le backend ; l'app ne fait que filtrer selon les préférences.

## Couche présentation

- Gestion d'état : toujours un `Cubit` (pas de `Bloc` à événements).
- Découpage d'une page :
  - `<feature>_page_route.dart` : la route de la feature.
  - `<feature>_screen.dart` : l'écran, qui définit uniquement la structure globale et délègue header, contenu, footer, etc. à des widgets dédiés.
- Un widget ne dépasse pas 100 lignes.
- Construire l'écran à partir de l'état du Cubit avec `BlocBuilder`.
- Erreurs : un état d'échec de chargement dans un `BlocBuilder` affiche `ErrorView` (dans un onglet) ou `ErrorPage` (écran poussé) de `lib/core/widgets/error/` ; une action ratée ou réussie dans un `BlocListener` affiche un toast (`showFailure` / `showSuccess`).
- Chargement : un écran qui affiche des données du back dessine son état de chargement avec de fausses données (`presentation/model/…_bones.dart`) et entoure seulement les blocs de données d'`AppSkeletonizer` (`lib/core/widgets/skeleton/`), jamais les titres ni les pictos fixes ; son Cubit utilise le mixin `SkeletonLoading`. Les dots `AppLoader` restent pour le démarrage, les formulaires et les petits chargements.
- Toujours afficher les probabilités en %, jamais le pronostic seul.
- Heures en fuseau Europe/Paris ; un match NHL après minuit apparaît dans « Demain » avec la mention de la nuit (« nuit de lundi à mardi »).
- Badges obligatoires : « gardien non confirmé » (NHL), « données limitées » (Magnus).

## Programmation fonctionnelle (fpdart)

- Jamais de `null` : utiliser `Option<T>`. Les DTO de `data/` peuvent recevoir du `null` depuis le JSON, le mapper le convertit en `Option` avant d'atteindre `domain/`.
- Erreurs : `Either`, et `TaskEither` pour l'asynchrone.
- Retour sans valeur d'un `TaskEither` : `Unit`, jamais `void`.
- `match` plutôt que `fold`.
- Composer les opérations simplement. C'est le Cubit qui appelle `run()`, en bout de chaîne.

### Émission des états dans un Cubit

Le `match` produit l'état, `emit` est appelé une seule fois via `map` :

```dart
// À faire
someRepo
  .loadSomething()
  .match(
    (failure) => ErrorState(failure.message),
    (success) => SuccessState(success),
  )
  .map(emit)
  .run();

// À ne pas faire
someRepo
  .loadSomething()
  .match(
    (failure) => emit(ErrorState(failure.message)),
    (success) => emit(SuccessState(success)),
  )
  .run();
```

## Style de code

- États immuables.
- Types somme plutôt que types produit : `sealed class` plutôt qu'`enum` (ex. `Outcome` = `Home` | `Draw` | `Away`, `League` = `Nhl` | `Magnus`, `Confidence` = `High` | `Medium` | `Low`).
- Jamais de `default` dans un `switch` sur une `sealed class`, pour garder l'exhaustivité.
- Expressions plutôt qu'instructions ; ternaire plutôt que `if`/`else`.
- **Aucun commentaire** a part les TODO dans le code créé ou modifié : le code doit se suffire à lui-même. Vaut aussi pour le Python.
- Icônes : toujours `lucide_icons_flutter` (`LucideIcons.*`), jamais `Icons.*` de Material. Vérifier que le nom existe dans `~/.pub-cache/hosted/pub.dev/lucide_icons_flutter-*/lib/lucide_icons.dart`.

## Backend Python (règles de l'algo)

- Typage complet, schémas `pydantic`, fonctions pures dans `features/` et `models/` ; les entrées/sorties réseau restent dans `ingest/` et `publish/`.
- Tout accès à la base passe par l'interface `storage/base.py` (implémentation actuelle : `storage/sqlite_store.py`). Les modèles et le backtest ne font jamais de SQL directement : changer de base (Supabase un jour) ne doit toucher qu'une classe.
- Schéma de la base : migrations numérotées dans `storage/migrations/NNN_*.sql`, appliquées via `PRAGMA user_version`. Ne jamais modifier une migration déjà appliquée, en ajouter une nouvelle.
- Le résultat 1N2 vient toujours du score à 60 min (somme des périodes 1 à 3 du play-by-play), jamais du score final.
- Les buts en cage vide sont marqués et exclus de l'estimation des forces.
- Aucune fuite de futur : une prédiction n'utilise que des données antérieures au coup d'envoi. Tout nouveau calcul de feature a un test qui le vérifie.
- Aucun coefficient fixé à la main : les β, ξ, w, ρ, k et les seuils sont appris ou réglés au backtest, puis stockés dans un fichier de paramètres versionné.
- Aucun changement de modèle ne passe en production sans battre la version précédente au backtest walk-forward (log loss et calibration sur la saison de validation). Le numéro `version_modele` est incrémenté et stocké avec chaque prédiction.
- Un coefficient d'ajustement doit être vérifié après réglage (valeur et effet en %) : un coefficient proche de 0 signale souvent un problème d'échelle ou de cible, pas une absence d'effet.
- L'effet du gardien s'estime sur les vrais buts, jamais sur le xG (le xG ne dépend pas du gardien).
- Ne jamais écraser une prédiction : chaque passage du job insère une ligne dans la base SQLite du job. La prédiction officielle d'un match est la dernière calculée avant le coup d'envoi.
- Le format des JSON publiés est un contrat versionné (`schema_version`) : tout changement de format met à jour en même temps le modèle pydantic, un test backend et le DTO Dart.
- Règles Winamax à respecter : le 1N2 hockey se joue sur le temps réglementaire ; vérifier si le pari buteur inclut la prolongation (et exclut les tirs au but) avant de calculer les buteurs.
- Ligue Magnus : tout vient de liguemagnus.com (service JSON `admin-ajax.php` pour le calendrier, JSON embarqué dans la page `/rencontre/{id}/` pour les buts, tirs et gardiens). Pas d'API-Hockey ni de clé. Le lecteur reste isolé dans `ingest/magnus_client.py` et `ingest/magnus_parse.py` : s'il casse, seule la Magnus est dégradée. Débit limité à une page par seconde, matchs terminés mis en cache.
- DEL (Allemagne) : tout vient du stockage JSON public qui alimente le site officiel (`s3.eu-west-1.amazonaws.com/de.hokejovyzapis.cz` : calendrier, buts avec situation et cage vide, gardiens, composition). Les mentions légales de penny-del.org autorisent l'usage privé et non commercial. Lecteur isolé dans `ingest/del_client.py` et `ingest/del_parse.py`, matchs terminés mis en cache. Pas de tirs un par un : comme la Magnus, forces sur les buts et gardien jugé sur ses arrêts.
- National League suisse et KHL : pas de source utilisable (API suisse fermée sans clé de la fédération, site KHL qui refuse tout accès automatique). Ne pas contourner.
- Identifiant d'équipe Magnus : `structure.id` du club (stable d'une saison à l'autre), jamais l'`equipe.id` qui change chaque saison.
- Pas de xG en Magnus (pas de coordonnées de tirs) : forces sur les buts seuls, gardien jugé sur les arrêts au-dessus de la moyenne de la ligue.
- Ne pas utiliser l'API EliteProspects, ni ESPN (leurs conditions interdisent respectivement l'usage pour les paris et la lecture par script).
- Gardiens annoncés, alignements et blessés NHL : Daily Faceoff, lecteur isolé dans `ingest/dfo_client.py` et `ingest/dfo_parse.py`, une page par seconde. S'il casse, le job continue avec le gardien prévu par la rotation. Une annonce n'est utilisée que si elle a été lue avant le calcul de la prédiction.

## Charte

- Rayons via `AppRadius` uniquement, jamais de valeur en dur : `hero` 28, `card` 24, `field` 14, `chip` 10, `pill` seulement pour les barres de progression et les indicateurs.
- Boutons à coins arrondis (14), sans ombre, jamais en pilule : toujours passer par `AppButton` (`lib/core/theme/app_button.dart`) et ses factories.
- Thème sombre « patinoire de nuit » (proposition, ajustable) :
  - fond `#0B1220`, surface `#141E30`, surface haute `#1C2940`, texte `#EAF2FB`, texte secondaire `#8EA0B8`, ligne `#26344D` ;
  - accent glace `#5CC8FF` ;
  - issues : 1 (domicile) `#5CC8FF`, N `#A3AEC2`, 2 (extérieur) `#FF8A4C` ;
  - confiance : haute `#2ED47A`, moyenne `#FFC145`, faible `#8EA0B8` ;
  - polices : Barlow Condensed (titres, scores, pourcentages, chiffres tabulaires) et Inter (texte) via `google_fonts`.
- Couleurs uniquement via `AppColors`, typo via `AppTypo`, espacements via `AppSpacing`, jamais de valeur en dur.
