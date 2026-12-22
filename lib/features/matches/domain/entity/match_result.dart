import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

class MatchResult extends Equatable {
  const MatchResult({
    required this.home60,
    required this.away60,
    required this.homeFinal,
    required this.awayFinal,
    required this.end,
    required this.outcome,
    required this.pickHit,
    required this.doubleChanceHit,
  });

  final int home60;
  final int away60;
  final int homeFinal;
  final int awayFinal;
  final MatchEnd end;
  final Outcome outcome;
  final Option<bool> pickHit;
  final Option<bool> doubleChanceHit;

  @override
  List<Object?> get props => [home60, away60, homeFinal, awayFinal, outcome, pickHit, doubleChanceHit];
}
