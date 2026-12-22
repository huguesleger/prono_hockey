import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/bets/presentation/model/amount_parser.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_options.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';

class BetDraft {
  const BetDraft({required this.match, required this.selection, required this.oddsText, required this.stakeText});

  static const minOdds = 1.01;

  final HockeyMatch match;
  final BetSelection selection;
  final String oddsText;
  final String stakeText;

  Option<double> get odds => AmountParser.parse(oddsText).filter((value) => value >= minOdds);

  Option<double> get stake => AmountParser.parse(stakeText);

  Option<Bet> toBet(DateTime now) => odds.flatMap(
    (odds) => stake.map(
      (stake) => Bet(
        id: '${match.id}-${now.microsecondsSinceEpoch}',
        matchId: match.id,
        league: match.league,
        matchLabel: '${match.home.abbrev} - ${match.away.abbrev}',
        start: match.start,
        selection: selection,
        label: BetOptions.label(selection, match),
        odds: odds,
        stake: stake,
        status: const Pending(),
        placedAt: now,
      ),
    ),
  );
}
