import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class Scorer extends Equatable {
  const Scorer({
    required this.playerId,
    required this.name,
    required this.teamId,
    required this.probability,
    required this.scored,
  });

  static const selectionThreshold = 0.4;

  final int playerId;
  final String name;
  final int teamId;
  final double probability;
  final Option<bool> scored;

  bool get selected => probability >= selectionThreshold;

  @override
  List<Object?> get props => [playerId, name, teamId, probability, scored];
}
