import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

sealed class BetSelection extends Equatable {
  const BetSelection();
}

class PickBet extends BetSelection {
  const PickBet(this.outcome);

  final Outcome outcome;

  @override
  List<Object?> get props => [outcome];
}

class DoubleChanceBet extends BetSelection {
  const DoubleChanceBet(this.doubleChance);

  final DoubleChance doubleChance;

  @override
  List<Object?> get props => [doubleChance];
}

class ScorerBet extends BetSelection {
  const ScorerBet({required this.playerId, required this.name});

  final int playerId;
  final String name;

  @override
  List<Object?> get props => [playerId, name];
}
