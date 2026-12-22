import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_mapper.dart';
import 'package:prono_hockey/features/performance/data/dto/performance_dto.dart';
import 'package:prono_hockey/features/performance/domain/entity/calibration_bin.dart';
import 'package:prono_hockey/features/performance/domain/entity/drift.dart';
import 'package:prono_hockey/features/performance/domain/entity/history_entry.dart';
import 'package:prono_hockey/features/performance/domain/entity/hit_rate.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';
import 'package:prono_hockey/features/performance/domain/entity/performance_report.dart';

extension PerformanceMapper on PerformanceDto {
  PerformanceReport toDomain({required bool fromCache}) => PerformanceReport(
    generatedAt: generatedAt,
    leagues: leagues.map((l) => l.toDomain()).toList(),
    fromCache: fromCache,
  );
}

extension on LeaguePerformanceDto {
  HitRate _level(String code) =>
      Option.fromNullable(byConfidence[code]).match(() => HitRate.empty, (r) => r.toDomain());

  LeaguePerformance toDomain() => LeaguePerformance(
    league: leagueOf(league),
    last7Days: last7Days.toDomain(),
    last30Days: last30Days.toDomain(),
    season: season.toDomain(),
    high: _level('HIGH'),
    medium: _level('MEDIUM'),
    low: _level('LOW'),
    scorers: scorers.toDomain(),
    calibration: calibration
        .map(
          (b) => CalibrationBin(low: b.low, high: b.high, count: b.count, announced: b.announced, observed: b.observed),
        )
        .toList(),
    drift: Drift(
      matches: drift.matches,
      announced: Option.fromNullable(drift.announced),
      observed: Option.fromNullable(drift.observed),
      alert: drift.alert,
    ),
    replayedMatches: replayedMatches,
    history: history.map((e) => e.toDomain()).toList(),
  );
}

extension on HitRateDto {
  HitRate toDomain() => HitRate(
    matches: matches,
    pickRate: Option.fromNullable(pickRate),
    doubleChanceMatches: doubleChanceMatches,
    doubleChanceRate: Option.fromNullable(doubleChanceRate),
  );
}

extension on HistoryEntryDto {
  HistoryEntry toDomain() => HistoryEntry(
    id: id,
    start: startTimeUtc,
    home: home.toDomain(),
    away: away.toDomain(),
    probabilities: probabilities.toDomain(),
    pick: outcomeOf(pick),
    doubleChance: Option.fromNullable(doubleChance).map(doubleChanceOf),
    confidence: confidenceOf(confidence),
    home60: home60,
    away60: away60,
    pickHit: pickHit,
    doubleChanceHit: Option.fromNullable(doubleChanceHit),
    replay: replay,
  );
}
