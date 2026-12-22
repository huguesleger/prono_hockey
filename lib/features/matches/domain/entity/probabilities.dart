import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

class Probabilities extends Equatable {
  const Probabilities({required this.home, required this.draw, required this.away});

  final double home;
  final double draw;
  final double away;

  double of(Outcome outcome) => switch (outcome) {
    Home() => home,
    Draw() => draw,
    Away() => away,
  };

  double ofDouble(DoubleChance chance) => switch (chance) {
    HomeOrDraw() => home + draw,
    DrawOrAway() => draw + away,
  };

  @override
  List<Object?> get props => [home, draw, away];
}
