///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsFr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$bets$fr bets = Translations$bets$fr.internal(_root);
	late final Translations$common$fr common = Translations$common$fr.internal(_root);
	late final Translations$home$fr home = Translations$home$fr.internal(_root);
	late final Translations$matches$fr matches = Translations$matches$fr.internal(_root);
	late final Translations$performance$fr performance = Translations$performance$fr.internal(_root);
	late final Translations$selection$fr selection = Translations$selection$fr.internal(_root);
	late final Translations$settings$fr settings = Translations$settings$fr.internal(_root);
}

// Path: bets
class Translations$bets$fr {
	Translations$bets$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mes paris'
	String get title => 'Mes paris';

	/// fr: 'Enregistrés sur ce téléphone'
	String get subtitle => 'Enregistrés sur ce téléphone';

	late final Translations$bets$summary$fr summary = Translations$bets$summary$fr.internal(_root);

	/// fr: 'Aucun pari suivi. Ouvre un match et appuie sur « Suivre un pari ».'
	String get empty => 'Aucun pari suivi. Ouvre un match et appuie sur « Suivre un pari ».';

	/// fr: 'En cours'
	String get pending => 'En cours';

	/// fr: 'Terminés'
	String get settled => 'Terminés';

	late final Translations$bets$status$fr status = Translations$bets$status$fr.internal(_root);

	/// fr: 'Supprimer'
	String get delete => 'Supprimer';

	/// fr: '${stake} à ${odds}'
	String line({required Object stake, required Object odds}) => '${stake} à ${odds}';

	late final Translations$bets$selection$fr selection = Translations$bets$selection$fr.internal(_root);
	late final Translations$bets$sheet$fr sheet = Translations$bets$sheet$fr.internal(_root);

	/// fr: 'Suivre un pari'
	String get track => 'Suivre un pari';

	/// fr: 'Pari ajouté'
	String get added => 'Pari ajouté';

	/// fr: 'Réglé automatiquement d'après le résultat à 60 minutes'
	String get autoSettled => 'Réglé automatiquement d\'après le résultat à 60 minutes';
}

// Path: common
class Translations$common$fr {
	Translations$common$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Prono Hockey'
	String get appName => 'Prono Hockey';

	late final Translations$common$error$fr error = Translations$common$error$fr.internal(_root);
	late final Translations$common$errorPage$fr errorPage = Translations$common$errorPage$fr.internal(_root);
}

// Path: home
class Translations$home$fr {
	Translations$home$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Pronostics'
	String get matches => 'Pronostics';

	/// fr: 'Sélection'
	String get selection => 'Sélection';

	/// fr: 'Performance'
	String get performance => 'Performance';

	/// fr: 'Paris'
	String get bets => 'Paris';

	/// fr: 'Réglages'
	String get settings => 'Réglages';
}

// Path: matches
class Translations$matches$fr {
	Translations$matches$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Pronostics'
	String get title => 'Pronostics';

	/// fr: '1N2 sur le temps réglementaire'
	String get subtitle => '1N2 sur le temps réglementaire';

	late final Translations$matches$tabs$fr tabs = Translations$matches$tabs$fr.internal(_root);
	late final Translations$matches$filter$fr filter = Translations$matches$filter$fr.internal(_root);

	/// fr: 'Mis à jour à ${time}'
	String updatedAt({required Object time}) => 'Mis à jour à ${time}';

	/// fr: 'Hors ligne · pronostics de ${time}'
	String offline({required Object time}) => 'Hors ligne · pronostics de ${time}';

	/// fr: 'Aucun match prévu.'
	String get empty => 'Aucun match prévu.';

	/// fr: 'Nuit de ${from} à ${to}'
	String night({required Object from, required Object to}) => 'Nuit de ${from} à ${to}';

	late final Translations$matches$outcome$fr outcome = Translations$matches$outcome$fr.internal(_root);

	/// fr: 'Prono ${code}'
	String pick({required Object code}) => 'Prono ${code}';

	/// fr: 'Double chance ${code}'
	String doubleChance({required Object code}) => 'Double chance ${code}';

	/// fr: 'Double chance sûre ${code}'
	String doubleChanceSafe({required Object code}) => 'Double chance sûre ${code}';

	late final Translations$matches$confidence$fr confidence = Translations$matches$confidence$fr.internal(_root);
	late final Translations$matches$badge$fr badge = Translations$matches$badge$fr.internal(_root);
	late final Translations$matches$status$fr status = Translations$matches$status$fr.internal(_root);
	late final Translations$matches$result$fr result = Translations$matches$result$fr.internal(_root);

	/// fr: 'Pronostic pas encore calculé'
	String get noPrediction => 'Pronostic pas encore calculé';

	late final Translations$matches$detail$fr detail = Translations$matches$detail$fr.internal(_root);
	late final Translations$matches$scorers$fr scorers = Translations$matches$scorers$fr.internal(_root);
}

// Path: performance
class Translations$performance$fr {
	Translations$performance$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Performance'
	String get title => 'Performance';

	/// fr: 'Pronostics jugés sur le score à 60 minutes'
	String get subtitle => 'Pronostics jugés sur le score à 60 minutes';

	late final Translations$performance$rates$fr rates = Translations$performance$rates$fr.internal(_root);
	late final Translations$performance$confidence$fr confidence = Translations$performance$confidence$fr.internal(_root);
	late final Translations$performance$scorers$fr scorers = Translations$performance$scorers$fr.internal(_root);
	late final Translations$performance$calibration$fr calibration = Translations$performance$calibration$fr.internal(_root);
	late final Translations$performance$drift$fr drift = Translations$performance$drift$fr.internal(_root);
	late final Translations$performance$history$fr history = Translations$performance$history$fr.internal(_root);

	/// fr: 'Dont ${count} matchs rejoués par le backtest : prédits sans connaître la suite, mais avec le vrai gardien titulaire.'
	String replayNote({required Object count}) => 'Dont ${count} matchs rejoués par le backtest : prédits sans connaître la suite, mais avec le vrai gardien titulaire.';
}

// Path: selection
class Translations$selection$fr {
	Translations$selection$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Sélection du jour'
	String get title => 'Sélection du jour';

	/// fr: 'Confiance haute et buteurs à 40 % et plus'
	String get subtitle => 'Confiance haute et buteurs à 40 % et plus';

	/// fr: 'Paris confiance haute'
	String get picks => 'Paris confiance haute';

	/// fr: 'Buteurs à 40 % et plus'
	String get scorers => 'Buteurs à 40 % et plus';

	/// fr: 'Aucun match à venir en confiance haute.'
	String get noPick => 'Aucun match à venir en confiance haute.';

	/// fr: 'Aucun buteur à venir au-dessus de 40 %.'
	String get noScorer => 'Aucun buteur à venir au-dessus de 40 %.';

	/// fr: '${away} chez ${home}'
	String vs({required Object away, required Object home}) => '${away} chez ${home}';
}

// Path: settings
class Translations$settings$fr {
	Translations$settings$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Réglages'
	String get title => 'Réglages';

	/// fr: 'Enregistrés sur ce téléphone'
	String get subtitle => 'Enregistrés sur ce téléphone';

	late final Translations$settings$mode$fr mode = Translations$settings$mode$fr.internal(_root);
	late final Translations$settings$leagues$fr leagues = Translations$settings$leagues$fr.internal(_root);
	late final Translations$settings$confidence$fr confidence = Translations$settings$confidence$fr.internal(_root);
	late final Translations$settings$bets$fr bets = Translations$settings$bets$fr.internal(_root);
}

// Path: bets.summary
class Translations$bets$summary$fr {
	Translations$bets$summary$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Bilan'
	String get profit => 'Bilan';

	/// fr: 'ROI'
	String get roi => 'ROI';

	/// fr: 'Réussite'
	String get hitRate => 'Réussite';

	/// fr: '${amount} misés'
	String staked({required Object amount}) => '${amount} misés';

	/// fr: '${amount} en cours'
	String pending({required Object amount}) => '${amount} en cours';

	/// fr: '—'
	String get none => '—';
}

// Path: bets.status
class Translations$bets$status$fr {
	Translations$bets$status$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'En cours'
	String get pending => 'En cours';

	/// fr: 'Gagné'
	String get won => 'Gagné';

	/// fr: 'Perdu'
	String get lost => 'Perdu';

	/// fr: 'Remboursé'
	String get refunded => 'Remboursé';
}

// Path: bets.selection
class Translations$bets$selection$fr {
	Translations$bets$selection$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Prono ${code} · ${team}'
	String pick({required Object code, required Object team}) => 'Prono ${code} · ${team}';

	/// fr: 'Prono N · match nul'
	String get draw => 'Prono N · match nul';

	/// fr: 'Double chance ${code}'
	String doubleChance({required Object code}) => 'Double chance ${code}';

	/// fr: 'Buteur · ${name}'
	String scorer({required Object name}) => 'Buteur · ${name}';
}

// Path: bets.sheet
class Translations$bets$sheet$fr {
	Translations$bets$sheet$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Suivre un pari'
	String get title => 'Suivre un pari';

	/// fr: 'Pari'
	String get choice => 'Pari';

	/// fr: 'Cote Winamax'
	String get odds => 'Cote Winamax';

	/// fr: 'Mise (€)'
	String get stake => 'Mise (€)';

	/// fr: 'Ajouter le pari'
	String get add => 'Ajouter le pari';

	/// fr: 'Indique une cote et une mise valides.'
	String get invalid => 'Indique une cote et une mise valides.';

	/// fr: 'Attention : ${amount} misés aujourd'hui avec ce pari, au-dessus de ta limite de ${limit}.'
	String overLimit({required Object amount, required Object limit}) => 'Attention : ${amount} misés aujourd\'hui avec ce pari, au-dessus de ta limite de ${limit}.';
}

// Path: common.error
class Translations$common$error$fr {
	Translations$common$error$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Une erreur est survenue, réessaie.'
	String get generic => 'Une erreur est survenue, réessaie.';

	/// fr: 'Pas de connexion internet.'
	String get network => 'Pas de connexion internet.';
}

// Path: common.errorPage
class Translations$common$errorPage$fr {
	Translations$common$errorPage$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$common$errorPage$generic$fr generic = Translations$common$errorPage$generic$fr.internal(_root);
	late final Translations$common$errorPage$network$fr network = Translations$common$errorPage$network$fr.internal(_root);

	/// fr: 'Réessayer'
	String get retry => 'Réessayer';

	/// fr: 'Retour'
	String get back => 'Retour';
}

// Path: matches.tabs
class Translations$matches$tabs$fr {
	Translations$matches$tabs$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Aujourd'hui'
	String get today => 'Aujourd\'hui';

	/// fr: 'Demain'
	String get tomorrow => 'Demain';
}

// Path: matches.filter
class Translations$matches$filter$fr {
	Translations$matches$filter$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Tout'
	String get all => 'Tout';

	/// fr: 'NHL'
	String get nhl => 'NHL';

	/// fr: 'Magnus'
	String get magnus => 'Magnus';

	/// fr: 'DEL'
	String get del => 'DEL';
}

// Path: matches.outcome
class Translations$matches$outcome$fr {
	Translations$matches$outcome$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '1'
	String get home => '1';

	/// fr: 'N'
	String get draw => 'N';

	/// fr: '2'
	String get away => '2';
}

// Path: matches.confidence
class Translations$matches$confidence$fr {
	Translations$matches$confidence$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Confiance haute'
	String get high => 'Confiance haute';

	/// fr: 'Confiance moyenne'
	String get medium => 'Confiance moyenne';

	/// fr: 'Confiance faible'
	String get low => 'Confiance faible';
}

// Path: matches.badge
class Translations$matches$badge$fr {
	Translations$matches$badge$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Gardien non confirmé'
	String get goalieUnconfirmed => 'Gardien non confirmé';

	/// fr: 'Données limitées'
	String get limitedData => 'Données limitées';

	/// fr: 'Modèles en désaccord'
	String get modelsDisagree => 'Modèles en désaccord';

	/// fr: 'Match serré'
	String get closeGame => 'Match serré';
}

// Path: matches.status
class Translations$matches$status$fr {
	Translations$matches$status$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'En cours'
	String get live => 'En cours';

	/// fr: 'Terminé'
	String get finished => 'Terminé';
}

// Path: matches.result
class Translations$matches$result$fr {
	Translations$matches$result$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: '60 min : ${home}-${away}'
	String at60({required Object home, required Object away}) => '60 min : ${home}-${away}';

	/// fr: 'Final ${home}-${away}'
	String finalScore({required Object home, required Object away}) => 'Final ${home}-${away}';

	/// fr: 'a.p.'
	String get overtime => 'a.p.';

	/// fr: 't.a.b.'
	String get shootout => 't.a.b.';

	/// fr: 'Prono juste'
	String get hit => 'Prono juste';

	/// fr: 'Prono raté'
	String get miss => 'Prono raté';
}

// Path: matches.detail
class Translations$matches$detail$fr {
	Translations$matches$detail$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Probabilités à 60 min'
	String get probabilities => 'Probabilités à 60 min';

	/// fr: 'Score le plus probable par issue'
	String get scores => 'Score le plus probable par issue';

	/// fr: 'Pourcentage : chance que le match finisse sur ce score exact à 60 min.'
	String get scoresHint => 'Pourcentage : chance que le match finisse sur ce score exact à 60 min.';

	/// fr: 'Victoire ${team}'
	String scoreWin({required Object team}) => 'Victoire ${team}';

	/// fr: 'Nul'
	String get scoreDraw => 'Nul';

	/// fr: 'Buts attendus'
	String get expectedGoals => 'Buts attendus';

	/// fr: 'Gardiens'
	String get goalies => 'Gardiens';

	/// fr: 'Confirmé'
	String get goalieConfirmed => 'Confirmé';

	/// fr: 'Probable'
	String get goalieProbable => 'Probable';

	/// fr: 'Inconnu'
	String get goalieUnknown => 'Inconnu';

	/// fr: 'Facteurs'
	String get factors => 'Facteurs';

	/// fr: '${days} j de repos'
	String rest({required Object days}) => '${days} j de repos';

	/// fr: '2e match en 2 jours'
	String get backToBack => '2e match en 2 jours';

	/// fr: 'Terrain neutre'
	String get neutralSite => 'Terrain neutre';

	/// fr: 'Avis des deux modèles'
	String get opinions => 'Avis des deux modèles';

	/// fr: 'Poisson (buts)'
	String get poisson => 'Poisson (buts)';

	/// fr: 'Elo (résultats)'
	String get elo => 'Elo (résultats)';

	/// fr: 'Résultat'
	String get result => 'Résultat';

	/// fr: 'Modèle ${version} · calculé le ${date}'
	String model({required Object version, required Object date}) => 'Modèle ${version} · calculé le ${date}';
}

// Path: matches.scorers
class Translations$matches$scorers$fr {
	Translations$matches$scorers$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Buteurs : ${names}'
	String card({required Object names}) => 'Buteurs : ${names}';

	/// fr: 'Prolongation comprise, hors tirs au but'
	String get rule => 'Prolongation comprise, hors tirs au but';

	/// fr: 'Buteurs probables'
	String get title => 'Buteurs probables';
}

// Path: performance.rates
class Translations$performance$rates$fr {
	Translations$performance$rates$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Taux de réussite'
	String get title => 'Taux de réussite';

	/// fr: 'Période'
	String get period => 'Période';

	/// fr: '1N2'
	String get pick => '1N2';

	/// fr: 'Double chance'
	String get doubleChance => 'Double chance';

	/// fr: '7 jours'
	String get last7 => '7 jours';

	/// fr: '30 jours'
	String get last30 => '30 jours';

	/// fr: 'Saison'
	String get season => 'Saison';

	/// fr: '${count} matchs'
	String matches({required Object count}) => '${count} matchs';

	/// fr: '—'
	String get none => '—';
}

// Path: performance.confidence
class Translations$performance$confidence$fr {
	Translations$performance$confidence$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Par niveau de confiance'
	String get title => 'Par niveau de confiance';

	/// fr: 'Haute'
	String get high => 'Haute';

	/// fr: 'Moyenne'
	String get medium => 'Moyenne';

	/// fr: 'Faible'
	String get low => 'Faible';
}

// Path: performance.scorers
class Translations$performance$scorers$fr {
	Translations$performance$scorers$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Buteurs à 40 % et plus'
	String get title => 'Buteurs à 40 % et plus';

	/// fr: '${rate} de réussite sur ${count} joueurs'
	String rate({required Object rate, required Object count}) => '${rate} de réussite sur ${count} joueurs';

	/// fr: 'Pas encore de buteur jugé.'
	String get empty => 'Pas encore de buteur jugé.';
}

// Path: performance.calibration
class Translations$performance$calibration$fr {
	Translations$performance$calibration$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Calibration'
	String get title => 'Calibration';

	/// fr: 'En bleu la probabilité annoncée, en vert la fréquence réalisée'
	String get legend => 'En bleu la probabilité annoncée, en vert la fréquence réalisée';

	/// fr: '${low}–${high} %'
	String bin({required Object low, required Object high}) => '${low}–${high} %';

	/// fr: '${count} issues'
	String count({required Object count}) => '${count} issues';
}

// Path: performance.drift
class Translations$performance$drift$fr {
	Translations$performance$drift$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Dérive : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés. Prudence sur les mises.'
	String alert({required Object observed, required Object count, required Object announced}) => 'Dérive : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés. Prudence sur les mises.';

	/// fr: 'Calibration stable : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés.'
	String ok({required Object observed, required Object count, required Object announced}) => 'Calibration stable : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés.';

	/// fr: 'Alerte de dérive active à partir de 100 matchs jugés (${count} pour l'instant).'
	String waiting({required Object count}) => 'Alerte de dérive active à partir de 100 matchs jugés (${count} pour l\'instant).';
}

// Path: performance.history
class Translations$performance$history$fr {
	Translations$performance$history$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Historique 30 jours'
	String get title => 'Historique 30 jours';

	/// fr: 'rejoué'
	String get replayed => 'rejoué';

	/// fr: 'Prono ${code} ${probability}'
	String pick({required Object code, required Object probability}) => 'Prono ${code} ${probability}';

	/// fr: 'Aucun match jugé sur 30 jours.'
	String get empty => 'Aucun match jugé sur 30 jours.';
}

// Path: settings.mode
class Translations$settings$mode$fr {
	Translations$settings$mode$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Mode'
	String get title => 'Mode';

	/// fr: 'Réussite'
	String get success => 'Réussite';

	/// fr: 'Le pari le plus probable de chaque match.'
	String get successHint => 'Le pari le plus probable de chaque match.';

	/// fr: 'Valeur'
	String get value => 'Valeur';

	/// fr: 'Bientôt : il faut d'abord brancher les cotes.'
	String get valueHint => 'Bientôt : il faut d\'abord brancher les cotes.';
}

// Path: settings.leagues
class Translations$settings$leagues$fr {
	Translations$settings$leagues$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Ligues suivies'
	String get title => 'Ligues suivies';

	/// fr: 'NHL'
	String get nhl => 'NHL';

	/// fr: 'Ligue Magnus'
	String get magnus => 'Ligue Magnus';

	/// fr: 'DEL (Allemagne)'
	String get del => 'DEL (Allemagne)';
}

// Path: settings.confidence
class Translations$settings$confidence$fr {
	Translations$settings$confidence$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Confiance minimale affichée'
	String get title => 'Confiance minimale affichée';

	/// fr: 'Toutes'
	String get low => 'Toutes';

	/// fr: 'Moyenne'
	String get medium => 'Moyenne';

	/// fr: 'Haute'
	String get high => 'Haute';
}

// Path: settings.bets
class Translations$settings$bets$fr {
	Translations$settings$bets$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Suivi des paris'
	String get title => 'Suivi des paris';

	/// fr: 'Suivre mes paris'
	String get tracking => 'Suivre mes paris';

	/// fr: 'Ajoute un onglet Paris et un bouton sur chaque match.'
	String get trackingHint => 'Ajoute un onglet Paris et un bouton sur chaque match.';

	/// fr: 'Mise max par jour (€)'
	String get limit => 'Mise max par jour (€)';

	/// fr: 'Vide : pas de limite'
	String get limitHint => 'Vide : pas de limite';
}

// Path: common.errorPage.generic
class Translations$common$errorPage$generic$fr {
	Translations$common$errorPage$generic$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Petit souci'
	String get title => 'Petit souci';

	/// fr: 'Les pronostics n'ont pas pu être lus. Réessaie dans un instant.'
	String get message => 'Les pronostics n\'ont pas pu être lus. Réessaie dans un instant.';
}

// Path: common.errorPage.network
class Translations$common$errorPage$network$fr {
	Translations$common$errorPage$network$fr.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// fr: 'Pas de connexion'
	String get title => 'Pas de connexion';

	/// fr: 'Vérifie ta connexion internet puis réessaie. Aucun pronostic n'est encore en cache sur ce téléphone.'
	String get message => 'Vérifie ta connexion internet puis réessaie. Aucun pronostic n\'est encore en cache sur ce téléphone.';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'bets.title' => 'Mes paris',
			'bets.subtitle' => 'Enregistrés sur ce téléphone',
			'bets.summary.profit' => 'Bilan',
			'bets.summary.roi' => 'ROI',
			'bets.summary.hitRate' => 'Réussite',
			'bets.summary.staked' => ({required Object amount}) => '${amount} misés',
			'bets.summary.pending' => ({required Object amount}) => '${amount} en cours',
			'bets.summary.none' => '—',
			'bets.empty' => 'Aucun pari suivi. Ouvre un match et appuie sur « Suivre un pari ».',
			'bets.pending' => 'En cours',
			'bets.settled' => 'Terminés',
			'bets.status.pending' => 'En cours',
			'bets.status.won' => 'Gagné',
			'bets.status.lost' => 'Perdu',
			'bets.status.refunded' => 'Remboursé',
			'bets.delete' => 'Supprimer',
			'bets.line' => ({required Object stake, required Object odds}) => '${stake} à ${odds}',
			'bets.selection.pick' => ({required Object code, required Object team}) => 'Prono ${code} · ${team}',
			'bets.selection.draw' => 'Prono N · match nul',
			'bets.selection.doubleChance' => ({required Object code}) => 'Double chance ${code}',
			'bets.selection.scorer' => ({required Object name}) => 'Buteur · ${name}',
			'bets.sheet.title' => 'Suivre un pari',
			'bets.sheet.choice' => 'Pari',
			'bets.sheet.odds' => 'Cote Winamax',
			'bets.sheet.stake' => 'Mise (€)',
			'bets.sheet.add' => 'Ajouter le pari',
			'bets.sheet.invalid' => 'Indique une cote et une mise valides.',
			'bets.sheet.overLimit' => ({required Object amount, required Object limit}) => 'Attention : ${amount} misés aujourd\'hui avec ce pari, au-dessus de ta limite de ${limit}.',
			'bets.track' => 'Suivre un pari',
			'bets.added' => 'Pari ajouté',
			'bets.autoSettled' => 'Réglé automatiquement d\'après le résultat à 60 minutes',
			'common.appName' => 'Prono Hockey',
			'common.error.generic' => 'Une erreur est survenue, réessaie.',
			'common.error.network' => 'Pas de connexion internet.',
			'common.errorPage.generic.title' => 'Petit souci',
			'common.errorPage.generic.message' => 'Les pronostics n\'ont pas pu être lus. Réessaie dans un instant.',
			'common.errorPage.network.title' => 'Pas de connexion',
			'common.errorPage.network.message' => 'Vérifie ta connexion internet puis réessaie. Aucun pronostic n\'est encore en cache sur ce téléphone.',
			'common.errorPage.retry' => 'Réessayer',
			'common.errorPage.back' => 'Retour',
			'home.matches' => 'Pronostics',
			'home.selection' => 'Sélection',
			'home.performance' => 'Performance',
			'home.bets' => 'Paris',
			'home.settings' => 'Réglages',
			'matches.title' => 'Pronostics',
			'matches.subtitle' => '1N2 sur le temps réglementaire',
			'matches.tabs.today' => 'Aujourd\'hui',
			'matches.tabs.tomorrow' => 'Demain',
			'matches.filter.all' => 'Tout',
			'matches.filter.nhl' => 'NHL',
			'matches.filter.magnus' => 'Magnus',
			'matches.filter.del' => 'DEL',
			'matches.updatedAt' => ({required Object time}) => 'Mis à jour à ${time}',
			'matches.offline' => ({required Object time}) => 'Hors ligne · pronostics de ${time}',
			'matches.empty' => 'Aucun match prévu.',
			'matches.night' => ({required Object from, required Object to}) => 'Nuit de ${from} à ${to}',
			'matches.outcome.home' => '1',
			'matches.outcome.draw' => 'N',
			'matches.outcome.away' => '2',
			'matches.pick' => ({required Object code}) => 'Prono ${code}',
			'matches.doubleChance' => ({required Object code}) => 'Double chance ${code}',
			'matches.doubleChanceSafe' => ({required Object code}) => 'Double chance sûre ${code}',
			'matches.confidence.high' => 'Confiance haute',
			'matches.confidence.medium' => 'Confiance moyenne',
			'matches.confidence.low' => 'Confiance faible',
			'matches.badge.goalieUnconfirmed' => 'Gardien non confirmé',
			'matches.badge.limitedData' => 'Données limitées',
			'matches.badge.modelsDisagree' => 'Modèles en désaccord',
			'matches.badge.closeGame' => 'Match serré',
			'matches.status.live' => 'En cours',
			'matches.status.finished' => 'Terminé',
			'matches.result.at60' => ({required Object home, required Object away}) => '60 min : ${home}-${away}',
			'matches.result.finalScore' => ({required Object home, required Object away}) => 'Final ${home}-${away}',
			'matches.result.overtime' => 'a.p.',
			'matches.result.shootout' => 't.a.b.',
			'matches.result.hit' => 'Prono juste',
			'matches.result.miss' => 'Prono raté',
			'matches.noPrediction' => 'Pronostic pas encore calculé',
			'matches.detail.probabilities' => 'Probabilités à 60 min',
			'matches.detail.scores' => 'Score le plus probable par issue',
			'matches.detail.scoresHint' => 'Pourcentage : chance que le match finisse sur ce score exact à 60 min.',
			'matches.detail.scoreWin' => ({required Object team}) => 'Victoire ${team}',
			'matches.detail.scoreDraw' => 'Nul',
			'matches.detail.expectedGoals' => 'Buts attendus',
			'matches.detail.goalies' => 'Gardiens',
			'matches.detail.goalieConfirmed' => 'Confirmé',
			'matches.detail.goalieProbable' => 'Probable',
			'matches.detail.goalieUnknown' => 'Inconnu',
			'matches.detail.factors' => 'Facteurs',
			'matches.detail.rest' => ({required Object days}) => '${days} j de repos',
			'matches.detail.backToBack' => '2e match en 2 jours',
			'matches.detail.neutralSite' => 'Terrain neutre',
			'matches.detail.opinions' => 'Avis des deux modèles',
			'matches.detail.poisson' => 'Poisson (buts)',
			'matches.detail.elo' => 'Elo (résultats)',
			'matches.detail.result' => 'Résultat',
			'matches.detail.model' => ({required Object version, required Object date}) => 'Modèle ${version} · calculé le ${date}',
			'matches.scorers.card' => ({required Object names}) => 'Buteurs : ${names}',
			'matches.scorers.rule' => 'Prolongation comprise, hors tirs au but',
			'matches.scorers.title' => 'Buteurs probables',
			'performance.title' => 'Performance',
			'performance.subtitle' => 'Pronostics jugés sur le score à 60 minutes',
			'performance.rates.title' => 'Taux de réussite',
			'performance.rates.period' => 'Période',
			'performance.rates.pick' => '1N2',
			'performance.rates.doubleChance' => 'Double chance',
			'performance.rates.last7' => '7 jours',
			'performance.rates.last30' => '30 jours',
			'performance.rates.season' => 'Saison',
			'performance.rates.matches' => ({required Object count}) => '${count} matchs',
			'performance.rates.none' => '—',
			'performance.confidence.title' => 'Par niveau de confiance',
			'performance.confidence.high' => 'Haute',
			'performance.confidence.medium' => 'Moyenne',
			'performance.confidence.low' => 'Faible',
			'performance.scorers.title' => 'Buteurs à 40 % et plus',
			'performance.scorers.rate' => ({required Object rate, required Object count}) => '${rate} de réussite sur ${count} joueurs',
			'performance.scorers.empty' => 'Pas encore de buteur jugé.',
			'performance.calibration.title' => 'Calibration',
			'performance.calibration.legend' => 'En bleu la probabilité annoncée, en vert la fréquence réalisée',
			'performance.calibration.bin' => ({required Object low, required Object high}) => '${low}–${high} %',
			'performance.calibration.count' => ({required Object count}) => '${count} issues',
			'performance.drift.alert' => ({required Object observed, required Object count, required Object announced}) => 'Dérive : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés. Prudence sur les mises.',
			'performance.drift.ok' => ({required Object observed, required Object count, required Object announced}) => 'Calibration stable : ${observed} de réussite sur les ${count} derniers matchs pour ${announced} annoncés.',
			'performance.drift.waiting' => ({required Object count}) => 'Alerte de dérive active à partir de 100 matchs jugés (${count} pour l\'instant).',
			'performance.history.title' => 'Historique 30 jours',
			'performance.history.replayed' => 'rejoué',
			'performance.history.pick' => ({required Object code, required Object probability}) => 'Prono ${code} ${probability}',
			'performance.history.empty' => 'Aucun match jugé sur 30 jours.',
			'performance.replayNote' => ({required Object count}) => 'Dont ${count} matchs rejoués par le backtest : prédits sans connaître la suite, mais avec le vrai gardien titulaire.',
			'selection.title' => 'Sélection du jour',
			'selection.subtitle' => 'Confiance haute et buteurs à 40 % et plus',
			'selection.picks' => 'Paris confiance haute',
			'selection.scorers' => 'Buteurs à 40 % et plus',
			'selection.noPick' => 'Aucun match à venir en confiance haute.',
			'selection.noScorer' => 'Aucun buteur à venir au-dessus de 40 %.',
			'selection.vs' => ({required Object away, required Object home}) => '${away} chez ${home}',
			'settings.title' => 'Réglages',
			'settings.subtitle' => 'Enregistrés sur ce téléphone',
			'settings.mode.title' => 'Mode',
			'settings.mode.success' => 'Réussite',
			'settings.mode.successHint' => 'Le pari le plus probable de chaque match.',
			'settings.mode.value' => 'Valeur',
			'settings.mode.valueHint' => 'Bientôt : il faut d\'abord brancher les cotes.',
			'settings.leagues.title' => 'Ligues suivies',
			'settings.leagues.nhl' => 'NHL',
			'settings.leagues.magnus' => 'Ligue Magnus',
			'settings.leagues.del' => 'DEL (Allemagne)',
			'settings.confidence.title' => 'Confiance minimale affichée',
			'settings.confidence.low' => 'Toutes',
			'settings.confidence.medium' => 'Moyenne',
			'settings.confidence.high' => 'Haute',
			'settings.bets.title' => 'Suivi des paris',
			'settings.bets.tracking' => 'Suivre mes paris',
			'settings.bets.trackingHint' => 'Ajoute un onglet Paris et un bouton sur chaque match.',
			'settings.bets.limit' => 'Mise max par jour (€)',
			'settings.bets.limitHint' => 'Vide : pas de limite',
			_ => null,
		};
	}
}
