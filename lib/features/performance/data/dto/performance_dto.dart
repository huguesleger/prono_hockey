import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';

class HitRateDto {
  HitRateDto.fromJson(Json json)
    : matches = json['matches'] as int,
      pickRate = (json['pick_hit_rate'] as num?)?.toDouble(),
      doubleChanceMatches = json['double_chance_matches'] as int,
      doubleChanceRate = (json['double_chance_hit_rate'] as num?)?.toDouble();

  final int matches;
  final double? pickRate;
  final int doubleChanceMatches;
  final double? doubleChanceRate;
}

class CalibrationBinDto {
  CalibrationBinDto.fromJson(Json json)
    : low = (json['low'] as num).toDouble(),
      high = (json['high'] as num).toDouble(),
      count = json['count'] as int,
      announced = (json['announced'] as num).toDouble(),
      observed = (json['observed'] as num).toDouble();

  final double low;
  final double high;
  final int count;
  final double announced;
  final double observed;
}

class DriftDto {
  DriftDto.fromJson(Json json)
    : matches = json['matches'] as int,
      announced = (json['announced'] as num?)?.toDouble(),
      observed = (json['observed'] as num?)?.toDouble(),
      alert = json['alert'] as bool;

  final int matches;
  final double? announced;
  final double? observed;
  final bool alert;
}

class HistoryEntryDto {
  HistoryEntryDto.fromJson(Json json)
    : id = json['id'] as int,
      startTimeUtc = DateTime.parse(json['start_time_utc'] as String),
      home = TeamDto.fromJson(json['home'] as Json),
      away = TeamDto.fromJson(json['away'] as Json),
      probabilities = ProbabilitiesDto.fromJson(json['probabilities'] as Json),
      pick = json['pick'] as String,
      doubleChance = json['double_chance'] as String?,
      confidence = json['confidence'] as String,
      home60 = json['home_60'] as int,
      away60 = json['away_60'] as int,
      pickHit = json['pick_hit'] as bool,
      doubleChanceHit = json['double_chance_hit'] as bool?,
      replay = json['replay'] as bool;

  final int id;
  final DateTime startTimeUtc;
  final TeamDto home;
  final TeamDto away;
  final ProbabilitiesDto probabilities;
  final String pick;
  final String? doubleChance;
  final String confidence;
  final int home60;
  final int away60;
  final bool pickHit;
  final bool? doubleChanceHit;
  final bool replay;
}

class LeaguePerformanceDto {
  LeaguePerformanceDto.fromJson(Json json)
    : league = json['league'] as String,
      last7Days = HitRateDto.fromJson(json['last_7_days'] as Json),
      last30Days = HitRateDto.fromJson(json['last_30_days'] as Json),
      season = HitRateDto.fromJson(json['season'] as Json),
      byConfidence = (json['by_confidence'] as Json).map((k, v) => MapEntry(k, HitRateDto.fromJson(v as Json))),
      scorers = HitRateDto.fromJson(json['scorer_selection'] as Json),
      calibration = (json['calibration'] as List).map((b) => CalibrationBinDto.fromJson(b as Json)).toList(),
      drift = DriftDto.fromJson(json['drift'] as Json),
      replayedMatches = json['replayed_matches'] as int,
      history = (json['history'] as List).map((e) => HistoryEntryDto.fromJson(e as Json)).toList();

  final String league;
  final HitRateDto last7Days;
  final HitRateDto last30Days;
  final HitRateDto season;
  final Map<String, HitRateDto> byConfidence;
  final HitRateDto scorers;
  final List<CalibrationBinDto> calibration;
  final DriftDto drift;
  final int replayedMatches;
  final List<HistoryEntryDto> history;
}

class PerformanceDto {
  PerformanceDto.fromJson(Json json)
    : schemaVersion = json['schema_version'] as int,
      generatedAt = DateTime.parse(json['generated_at'] as String),
      leagues = (json['leagues'] as List).map((l) => LeaguePerformanceDto.fromJson(l as Json)).toList();

  static const supportedSchema = 1;

  final int schemaVersion;
  final DateTime generatedAt;
  final List<LeaguePerformanceDto> leagues;
}
