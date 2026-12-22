import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';

class PerformanceReport extends Equatable {
  const PerformanceReport({required this.generatedAt, required this.leagues, required this.fromCache});

  final DateTime generatedAt;
  final List<LeaguePerformance> leagues;
  final bool fromCache;

  @override
  List<Object?> get props => [generatedAt, leagues, fromCache];
}
