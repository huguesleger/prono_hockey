import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

class BetSettlement {
  static bool _covers(DoubleChance value, Outcome outcome) => switch (value) {
    HomeOrDraw() => outcome is! Away,
    DrawOrAway() => outcome is! Home,
  };

  static BetStatus _status(bool won) => won ? const Won() : const Lost();

  static Option<BetStatus> of(Bet bet, HockeyMatch match) => match.result.flatMap(
    (result) => switch (bet.selection) {
      PickBet(:final outcome) => Some(_status(outcome == result.outcome)),
      DoubleChanceBet(:final doubleChance) => Some(_status(_covers(doubleChance, result.outcome))),
      ScorerBet(:final playerId) => Option.fromNullable(
        match.scorers.where((s) => s.playerId == playerId).firstOrNull,
      ).flatMap((scorer) => scorer.scored).map(_status),
    },
  );

  static List<Bet> settle(List<Bet> bets, List<HockeyMatch> matches) {
    final byId = {for (final m in matches) m.id: m};
    return bets
        .map(
          (bet) => bet.status is Pending
              ? Option.fromNullable(byId[bet.matchId]).flatMap((m) => of(bet, m)).match(() => bet, bet.withStatus)
              : bet,
        )
        .toList();
  }
}
