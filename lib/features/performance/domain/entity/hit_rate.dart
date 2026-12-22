import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class HitRate extends Equatable {
  const HitRate({
    required this.matches,
    required this.pickRate,
    required this.doubleChanceMatches,
    required this.doubleChanceRate,
  });

  static const empty = HitRate(matches: 0, pickRate: None(), doubleChanceMatches: 0, doubleChanceRate: None());

  final int matches;
  final Option<double> pickRate;
  final int doubleChanceMatches;
  final Option<double> doubleChanceRate;

  @override
  List<Object?> get props => [matches, pickRate, doubleChanceMatches, doubleChanceRate];
}
