import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_screen.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';
import 'package:prono_hockey/features/selection/presentation/model/daily_selection.dart';
import 'package:prono_hockey/features/selection/presentation/selection_screen.dart';

import '../../helpers/app_scope.dart';
import '../matches/fixtures.dart';

class _MockRepository extends Mock implements MatchesRepository {}

Scorer _scorer(int id, String name, double p) =>
    Scorer(playerId: id, name: name, teamId: 1, probability: p, scored: const None());

void main() {
  final now = DateTime.utc(2026, 12, 21, 10);
  final matches = [
    sampleMatch(
      id: 1,
      start: DateTime.utc(2026, 12, 21, 19),
      confidence: const High(),
      scorers: [_scorer(10, 'Jake Guentzel', 0.43), _scorer(11, 'Brayden Point', 0.36)],
    ),
    sampleMatch(id: 2, start: DateTime.utc(2026, 12, 21, 20), scorers: [_scorer(20, 'Cutter Gauthier', 0.45)]),
    sampleMatch(id: 3, start: DateTime.utc(2026, 12, 22, 19), confidence: const Low()),
  ];

  test('la sélection garde la confiance haute et les buteurs à 40 % et plus', () {
    final selection = DailySelection.of(MatchDays.build(matches, const AllLeagues(), now), now);

    expect(selection.today.picks.map((m) => m.id), [1]);
    expect(selection.today.scorers.map((s) => s.scorer.name), ['Cutter Gauthier', 'Jake Guentzel']);
    expect(selection.tomorrow.picks, isEmpty);
    expect(selection.tomorrow.scorers, isEmpty);
  });

  test('la sélection écarte les matchs commencés ou terminés', () {
    final later = DateTime.utc(2026, 12, 21, 19, 30);
    final selection = DailySelection.of(MatchDays.build(matches, const AllLeagues(), later), later);

    expect(selection.today.picks, isEmpty);
    expect(selection.today.scorers.map((s) => s.scorer.name), ['Cutter Gauthier']);
  });

  test('un match marqué terminé n\'est plus proposé', () {
    final finished = [
      sampleMatch(id: 4, start: DateTime.utc(2026, 12, 21, 19), confidence: const High(), status: const Finished()),
    ];
    final selection = DailySelection.of(MatchDays.build(finished, const AllLeagues(), now), now);

    expect(selection.today.picks, isEmpty);
  });

  testWidgets('l\'écran Sélection ouvre le détail du match', (tester) async {
    final repository = _MockRepository();
    when(
      () => repository.loadUpcoming(),
    ).thenReturn(TaskEither.right(MatchFeed(generatedAt: now, matches: matches, fromCache: false)));
    await tester.pumpWidget(
      appScope(
        child: BlocProvider(
          create: (_) => MatchesCubit(repository: repository, clock: () => now)..load(),
          child: const SelectionScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Cutter Gauthier'), findsOneWidget);
    expect(find.text('Brayden Point'), findsNothing);
    expect(find.text(t.selection.noPick), findsOneWidget);

    await tester.tap(find.text('Jake Guentzel'));
    await tester.pumpAndSettle();
    expect(find.byType(MatchDetailScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text(t.matches.scorers.title), 200);
    expect(find.text(t.matches.scorers.title), findsOneWidget);
    expect(find.text('Brayden Point'), findsOneWidget);
  });
}
