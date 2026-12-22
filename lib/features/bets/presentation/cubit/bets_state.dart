import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';

sealed class BetsFeedback extends Equatable {
  const BetsFeedback();
}

class BetAdded extends BetsFeedback {
  const BetAdded(this.at);

  final DateTime at;

  @override
  List<Object?> get props => [at];
}

class BetsSaveFailed extends BetsFeedback {
  const BetsSaveFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

class BetsState extends Equatable {
  const BetsState({required this.bets, required this.loaded, required this.feedback});

  static const initial = BetsState(bets: [], loaded: false, feedback: None());

  final List<Bet> bets;
  final bool loaded;
  final Option<BetsFeedback> feedback;

  @override
  List<Object?> get props => [bets, loaded, feedback];
}
