typedef Json = Map<String, dynamic>;

class ProbabilitiesDto {
  ProbabilitiesDto.fromJson(Json json)
    : p1 = (json['p1'] as num).toDouble(),
      pn = (json['pn'] as num).toDouble(),
      p2 = (json['p2'] as num).toDouble();

  final double p1;
  final double pn;
  final double p2;
}

class TeamDto {
  TeamDto.fromJson(Json json)
    : id = json['id'] as int,
      abbrev = json['abbrev'] as String,
      name = json['name'] as String,
      logoUrl = json['logo_url'] as String?;

  final int id;
  final String abbrev;
  final String name;
  final String? logoUrl;
}

class ScoreDto {
  ScoreDto.fromJson(Json json)
    : home = json['home'] as int,
      away = json['away'] as int,
      probability = (json['probability'] as num).toDouble();

  final int home;
  final int away;
  final double probability;
}

class GoalieDto {
  GoalieDto.fromJson(Json json) : name = json['name'] as String?, confirmed = json['confirmed'] as bool;

  final String? name;
  final bool confirmed;
}

class FactorsDto {
  FactorsDto.fromJson(Json json)
    : homeRestDays = json['home_rest_days'] as int,
      awayRestDays = json['away_rest_days'] as int,
      homeBackToBack = json['home_back_to_back'] as bool,
      awayBackToBack = json['away_back_to_back'] as bool,
      neutralSite = json['neutral_site'] as bool;

  final int homeRestDays;
  final int awayRestDays;
  final bool homeBackToBack;
  final bool awayBackToBack;
  final bool neutralSite;
}

class ScoresByOutcomeDto {
  ScoresByOutcomeDto.fromJson(Json json)
    : home = ScoreDto.fromJson(json['home'] as Json),
      draw = ScoreDto.fromJson(json['draw'] as Json),
      away = ScoreDto.fromJson(json['away'] as Json);

  final ScoreDto home;
  final ScoreDto draw;
  final ScoreDto away;
}

class PredictionDto {
  PredictionDto.fromJson(Json json)
    : probabilities = ProbabilitiesDto.fromJson(json['probabilities'] as Json),
      pick = json['pick'] as String,
      doubleChance = json['double_chance'] as String?,
      doubleChanceSafe = json['double_chance_safe'] as bool,
      confidence = json['confidence'] as String,
      closeGame = json['close_game'] as bool,
      modelsDisagree = json['models_disagree'] as bool,
      expectedHome = ((json['expected_goals'] as Json)['home'] as num).toDouble(),
      expectedAway = ((json['expected_goals'] as Json)['away'] as num).toDouble(),
      scoresByOutcome = switch (json['scores_by_outcome']) {
        final Json scores => ScoresByOutcomeDto.fromJson(scores),
        _ => null,
      },
      poisson = ProbabilitiesDto.fromJson((json['opinions'] as Json)['poisson'] as Json),
      elo = ProbabilitiesDto.fromJson((json['opinions'] as Json)['elo'] as Json),
      homeGoalie = GoalieDto.fromJson((json['goalies'] as Json)['home'] as Json),
      awayGoalie = GoalieDto.fromJson((json['goalies'] as Json)['away'] as Json),
      factors = FactorsDto.fromJson(json['factors'] as Json),
      modelVersion = json['model_version'] as String,
      computedAt = DateTime.parse(json['computed_at'] as String);

  final ProbabilitiesDto probabilities;
  final String pick;
  final String? doubleChance;
  final bool doubleChanceSafe;
  final String confidence;
  final bool closeGame;
  final bool modelsDisagree;
  final double expectedHome;
  final double expectedAway;
  final ScoresByOutcomeDto? scoresByOutcome;
  final ProbabilitiesDto poisson;
  final ProbabilitiesDto elo;
  final GoalieDto homeGoalie;
  final GoalieDto awayGoalie;
  final FactorsDto factors;
  final String modelVersion;
  final DateTime computedAt;
}

class ResultDto {
  ResultDto.fromJson(Json json)
    : home60 = json['home_60'] as int,
      away60 = json['away_60'] as int,
      homeFinal = json['home_final'] as int,
      awayFinal = json['away_final'] as int,
      end = json['end'] as String,
      outcome = json['outcome'] as String,
      pickHit = json['pick_hit'] as bool?,
      doubleChanceHit = json['double_chance_hit'] as bool?;

  final int home60;
  final int away60;
  final int homeFinal;
  final int awayFinal;
  final String end;
  final String outcome;
  final bool? pickHit;
  final bool? doubleChanceHit;
}

class ScorerDto {
  ScorerDto.fromJson(Json json)
    : playerId = json['player_id'] as int,
      name = json['name'] as String,
      teamId = json['team_id'] as int,
      probability = (json['probability'] as num).toDouble(),
      scored = json['scored'] as bool?;

  final int playerId;
  final String name;
  final int teamId;
  final double probability;
  final bool? scored;
}

class GameCardDto {
  GameCardDto.fromJson(Json json)
    : id = json['id'] as int,
      league = json['league'] as String,
      startTimeUtc = DateTime.parse(json['start_time_utc'] as String),
      status = json['status'] as String,
      home = TeamDto.fromJson(json['home'] as Json),
      away = TeamDto.fromJson(json['away'] as Json),
      limitedData = json['limited_data'] as bool,
      prediction = switch (json['prediction']) {
        final Json p => PredictionDto.fromJson(p),
        _ => null,
      },
      result = switch (json['result']) {
        final Json r => ResultDto.fromJson(r),
        _ => null,
      },
      scorers = (json['scorers'] as List).map((s) => ScorerDto.fromJson(s as Json)).toList();

  final int id;
  final String league;
  final DateTime startTimeUtc;
  final String status;
  final TeamDto home;
  final TeamDto away;
  final bool limitedData;
  final PredictionDto? prediction;
  final ResultDto? result;
  final List<ScorerDto> scorers;
}

class UpcomingDto {
  UpcomingDto.fromJson(Json json)
    : schemaVersion = json['schema_version'] as int,
      generatedAt = DateTime.parse(json['generated_at'] as String),
      games = (json['games'] as List).map((g) => GameCardDto.fromJson(g as Json)).toList();

  static const supportedSchema = 1;

  final int schemaVersion;
  final DateTime generatedAt;
  final List<GameCardDto> games;
}
