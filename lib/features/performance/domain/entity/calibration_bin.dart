import 'package:equatable/equatable.dart';

class CalibrationBin extends Equatable {
  const CalibrationBin({
    required this.low,
    required this.high,
    required this.count,
    required this.announced,
    required this.observed,
  });

  final double low;
  final double high;
  final int count;
  final double announced;
  final double observed;

  @override
  List<Object?> get props => [low, high, count, announced, observed];
}
