import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class Drift extends Equatable {
  const Drift({required this.matches, required this.announced, required this.observed, required this.alert});

  final int matches;
  final Option<double> announced;
  final Option<double> observed;
  final bool alert;

  @override
  List<Object?> get props => [matches, announced, observed, alert];
}
