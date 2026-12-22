import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';
import 'package:prono_hockey/features/performance/domain/entity/performance_report.dart';

sealed class PerformanceState extends Equatable {
  const PerformanceState();
}

class PerformanceLoading extends PerformanceState {
  const PerformanceLoading(this.bones);

  final LeaguePerformance bones;

  @override
  List<Object?> get props => [bones];
}

class PerformanceLoaded extends PerformanceState {
  const PerformanceLoaded({required this.report, required this.league});

  final PerformanceReport report;
  final League league;

  Option<LeaguePerformance> get selected =>
      Option.fromNullable(report.leagues.where((l) => l.league == league).firstOrNull);

  @override
  List<Object?> get props => [report, league];
}

class PerformanceFailed extends PerformanceState {
  const PerformanceFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
