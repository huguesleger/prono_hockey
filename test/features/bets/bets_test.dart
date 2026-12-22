import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/bets/data/bet_codec.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_state.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_draft.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_settlement.dart';
import 'package:prono_hockey/features/bets/presentation/model/bets_summary.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';

import '../../helpers/app_scope.dart';
import '../matches/fixtures.dart';

void main() {
  final start = DateTime.utc(2026, 12, 21, 19);
  final upcoming = sampleMatch(id: 1, start: start);
  final scorers = [
    const Scorer(playerId: 7, name: 'Jake Guentzel', teamId: 1, probability: 0.43, scored: Some(true)),
    const Scorer(playerId: 8, name: 'Brayden Point', teamId: 1, probability: 0.36, scored: Some(false)),
  ];
  final drawAfter60 = sampleMatch(
    id: 1,
    start: start,
    status: const Finished(),
    scorers: scorers,
    result: const Some(
      MatchResult(
        home60: 2,
        away60: 2,
        homeFinal: 3,
        awayFinal: 2,
        end: Overtime(),
        outcome: Draw(),
        pickHit: Some(false),
        doubleChanceHit: Some(true),
      ),
    ),
  );

  Bet bet(BetSelection selection, {double stake = 10, double odds = 2, BetStatus status = const Pending()}) => BetDraft(
    match: upcoming,
    selection: selection,
    oddsText: '$odds',
    stakeText: '$stake',
  ).toBet(start.subtract(const Duration(hours: 2))).match(() => fail('pari invalide'), (b) => b.withStatus(status));

  test('le formulaire accepte la virgule et refuse une cote sous 1,01', () {
    final draft = BetDraft(match: upcoming, selection: const PickBet(Home()), oddsText: '1,85', stakeText: '10');
    expect(draft.odds, const Some(1.85));
    expect(
      BetDraft(match: upcoming, selection: const PickBet(Home()), oddsText: '1', stakeText: '10').odds.isNone(),
      isTrue,
    );
    expect(
      BetDraft(match: upcoming, selection: const PickBet(Home()), oddsText: '2', stakeText: '').toBet(start).isNone(),
      isTrue,
    );
  });

  test('réglé sur le score à 60 minutes, buteur prolongation comprise', () {
    expect(BetSettlement.of(bet(const PickBet(Home())), drawAfter60), const Some(Lost()));
    expect(BetSettlement.of(bet(const PickBet(Draw())), drawAfter60), const Some(Won()));
    expect(BetSettlement.of(bet(const DoubleChanceBet(HomeOrDraw())), drawAfter60), const Some(Won()));
    expect(BetSettlement.of(bet(const ScorerBet(playerId: 7, name: 'Jake Guentzel')), drawAfter60), const Some(Won()));
    expect(BetSettlement.of(bet(const ScorerBet(playerId: 8, name: 'Brayden Point')), drawAfter60), const Some(Lost()));
    expect(BetSettlement.of(bet(const ScorerBet(playerId: 9, name: 'Autre')), drawAfter60), const None());
    expect(BetSettlement.of(bet(const PickBet(Draw())), upcoming), const None());
  });

  test('bilan, ROI et réussite ignorent les paris en cours', () {
    final summary = BetsSummary.of([
      bet(const PickBet(Home()), status: const Won()),
      bet(const PickBet(Home()), status: const Lost()),
      bet(const PickBet(Home()), status: const Refunded()),
      bet(const PickBet(Home()), stake: 50),
    ]);
    expect(summary.profit, 0);
    expect(summary.staked, 30);
    expect(summary.pending, 50);
    expect(summary.hitRate, const Some(0.5));
    expect(summary.roi, const Some(0.0));
  });

  test('un pari survit à l\'encodage local', () {
    final original = bet(const ScorerBet(playerId: 7, name: 'Jake Guentzel'), status: const Won());
    final decoded = BetCodec.decode(BetCodec.encode(original));
    expect(decoded, original);
    expect(decoded.label, original.label);
    expect(decoded.start, original.start);
  });

  test('le cubit ajoute, règle automatiquement et enregistre', () async {
    final repository = MemoryBetsRepository();
    final cubit = BetsCubit(repository: repository);
    await cubit.load();
    await cubit.add(bet(const PickBet(Draw())));
    expect(cubit.state.feedback.toNullable(), isA<BetAdded>());

    await cubit.settleWith([drawAfter60]);
    expect(cubit.state.bets.single.status, const Won());
    expect(repository.bets.single.status, const Won());

    await cubit.remove(cubit.state.bets.single.id);
    expect(repository.bets, isEmpty);
  });
}
