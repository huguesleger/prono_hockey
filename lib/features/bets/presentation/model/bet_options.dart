import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';

class BetOptions {
  static List<BetSelection> of(HockeyMatch match) => [
    const PickBet(Home()),
    const PickBet(Draw()),
    const PickBet(Away()),
    const DoubleChanceBet(HomeOrDraw()),
    const DoubleChanceBet(DrawOrAway()),
    ...match.scorers.map((s) => ScorerBet(playerId: s.playerId, name: s.name)),
  ];

  static BetSelection suggested(HockeyMatch match) =>
      match.prediction.match(() => const PickBet(Home()), (p) => PickBet(p.pick));

  static String _doubleCode(DoubleChance value) => switch (value) {
    HomeOrDraw() => '1N',
    DrawOrAway() => 'N2',
  };

  static String label(BetSelection selection, HockeyMatch match) => switch (selection) {
    PickBet(outcome: Draw()) => t.bets.selection.draw,
    PickBet(outcome: final Home outcome) => t.bets.selection.pick(code: outcome.code, team: match.home.name),
    PickBet(outcome: final Away outcome) => t.bets.selection.pick(code: outcome.code, team: match.away.name),
    DoubleChanceBet(:final doubleChance) => t.bets.selection.doubleChance(code: _doubleCode(doubleChance)),
    ScorerBet(:final name) => t.bets.selection.scorer(name: name),
  };

  static String chip(BetSelection selection) => switch (selection) {
    PickBet(:final outcome) => outcome.code,
    DoubleChanceBet(:final doubleChance) => _doubleCode(doubleChance),
    ScorerBet(:final name) => name,
  };
}
