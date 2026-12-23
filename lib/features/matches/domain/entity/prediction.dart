import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';

class ScoreLine extends Equatable {
  const ScoreLine({required this.home, required this.away, required this.probability});

  final int home;
  final int away;
  final double probability;

  @override
  List<Object?> get props => [home, away, probability];
}

class OutcomeScores extends Equatable {
  const OutcomeScores({required this.home, required this.draw, required this.away});

  final ScoreLine home;
  final ScoreLine draw;
  final ScoreLine away;

  ScoreLine of(Outcome outcome) => switch (outcome) {
    Home() => home,
    Draw() => draw,
    Away() => away,
  };

  @override
  List<Object?> get props => [home, draw, away];
}

class Goalie extends Equatable {
  const Goalie({required this.name, required this.confirmed});

  final Option<String> name;
  final bool confirmed;

  @override
  List<Object?> get props => [name, confirmed];
}

class SideFactors extends Equatable {
  const SideFactors({required this.restDays, required this.backToBack});

  final int restDays;
  final bool backToBack;

  @override
  List<Object?> get props => [restDays, backToBack];
}

class Prediction extends Equatable {
  const Prediction({
    required this.probabilities,
    required this.pick,
    required this.doubleChance,
    required this.doubleChanceSafe,
    required this.confidence,
    required this.closeGame,
    required this.modelsDisagree,
    required this.expectedHome,
    required this.expectedAway,
    required this.outcomeScores,
    required this.poisson,
    required this.elo,
    required this.homeGoalie,
    required this.awayGoalie,
    required this.homeFactors,
    required this.awayFactors,
    required this.neutralSite,
    required this.modelVersion,
    required this.computedAt,
  });

  final Probabilities probabilities;
  final Outcome pick;
  final Option<DoubleChance> doubleChance;
  final bool doubleChanceSafe;
  final Confidence confidence;
  final bool closeGame;
  final bool modelsDisagree;
  final double expectedHome;
  final double expectedAway;
  final Option<OutcomeScores> outcomeScores;
  final Probabilities poisson;
  final Probabilities elo;
  final Goalie homeGoalie;
  final Goalie awayGoalie;
  final SideFactors homeFactors;
  final SideFactors awayFactors;
  final bool neutralSite;
  final String modelVersion;
  final DateTime computedAt;

  bool get goaliesConfirmed => homeGoalie.confirmed && awayGoalie.confirmed;

  @override
  List<Object?> get props => [
    probabilities,
    pick,
    doubleChance,
    doubleChanceSafe,
    confidence,
    closeGame,
    modelsDisagree,
    expectedHome,
    expectedAway,
    outcomeScores,
    poisson,
    elo,
    homeGoalie,
    awayGoalie,
    homeFactors,
    awayFactors,
    neutralSite,
    modelVersion,
    computedAt,
  ];
}
