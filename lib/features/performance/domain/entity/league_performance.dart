import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/domain/entity/calibration_bin.dart';
import 'package:prono_hockey/features/performance/domain/entity/drift.dart';
import 'package:prono_hockey/features/performance/domain/entity/history_entry.dart';
import 'package:prono_hockey/features/performance/domain/entity/hit_rate.dart';

class LeaguePerformance extends Equatable {
  const LeaguePerformance({
    required this.league,
    required this.last7Days,
    required this.last30Days,
    required this.season,
    required this.high,
    required this.medium,
    required this.low,
    required this.scorers,
    required this.calibration,
    required this.drift,
    required this.replayedMatches,
    required this.history,
  });

  final League league;
  final HitRate last7Days;
  final HitRate last30Days;
  final HitRate season;
  final HitRate high;
  final HitRate medium;
  final HitRate low;
  final HitRate scorers;
  final List<CalibrationBin> calibration;
  final Drift drift;
  final int replayedMatches;
  final List<HistoryEntry> history;

  @override
  List<Object?> get props => [
    league,
    last7Days,
    last30Days,
    season,
    high,
    medium,
    low,
    scorers,
    calibration,
    drift,
    history,
  ];
}
