import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';

class HistoryEntry extends Equatable {
  const HistoryEntry({
    required this.id,
    required this.start,
    required this.home,
    required this.away,
    required this.probabilities,
    required this.pick,
    required this.doubleChance,
    required this.confidence,
    required this.home60,
    required this.away60,
    required this.pickHit,
    required this.doubleChanceHit,
    required this.replay,
  });

  final int id;
  final DateTime start;
  final Team home;
  final Team away;
  final Probabilities probabilities;
  final Outcome pick;
  final Option<DoubleChance> doubleChance;
  final Confidence confidence;
  final int home60;
  final int away60;
  final bool pickHit;
  final Option<bool> doubleChanceHit;
  final bool replay;

  @override
  List<Object?> get props => [id, start, pick, confidence, home60, away60, pickHit, doubleChanceHit, replay];
}
