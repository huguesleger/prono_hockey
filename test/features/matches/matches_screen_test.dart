import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_screen.dart';
import 'package:prono_hockey/features/matches/presentation/matches_screen.dart';

import '../../helpers/app_scope.dart';
import 'fixtures.dart';

class _MockRepository extends Mock implements MatchesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 21, 10);
  final feed = MatchFeed(
    generatedAt: now,
    fromCache: false,
    matches: [
      sampleMatch(id: 1, start: DateTime.utc(2026, 12, 21, 19)),
      sampleMatch(id: 2, start: DateTime.utc(2026, 12, 22, 0, 30), confidence: const High()),
      sampleMatch(id: 3, start: DateTime.utc(2026, 12, 22, 18), league: const Magnus()),
    ],
  );

  Future<void> pumpScreen(WidgetTester tester, {AppSettings settings = AppSettings.defaults}) async {
    final repository = _MockRepository();
    when(() => repository.loadUpcoming()).thenReturn(TaskEither.right(feed));
    await tester.pumpWidget(
      appScope(
        settings: settings,
        child: BlocProvider(
          create: (_) => MatchesCubit(repository: repository, clock: () => now)..load(),
          child: const MatchesScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  testWidgets('onglets, filtre de ligue et ouverture du détail', (tester) async {
    await pumpScreen(tester);
    expect(find.text(t.matches.confidence.medium), findsOneWidget);

    await tester.tap(find.text(t.matches.tabs.tomorrow));
    await tester.pumpAndSettle();
    expect(find.text(t.matches.night(from: 'lun.', to: 'mar.')), findsOneWidget);
    expect(find.text(t.matches.badge.limitedData), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterPill, t.matches.filter.nhl));
    await tester.pumpAndSettle();
    expect(find.text(t.matches.badge.limitedData), findsNothing);
    expect(find.text(t.matches.confidence.high), findsOneWidget);

    await tester.tap(find.text(t.matches.confidence.high));
    await tester.pumpAndSettle();
    expect(find.byType(MatchDetailScreen), findsOneWidget);
    expect(find.text(t.matches.detail.probabilities), findsOneWidget);
    expect(find.text(t.bets.track), findsOneWidget);
    await tester.scrollUntilVisible(find.text(t.matches.detail.goalies), 200);
    expect(find.text(t.matches.detail.goalies), findsOneWidget);
  });

  testWidgets('les réglages masquent les ligues non suivies et la confiance trop basse', (tester) async {
    await pumpScreen(
      tester,
      settings: AppSettings.defaults.copyWith(magnus: false, del: false, minConfidence: const High()),
    );
    expect(find.byType(FilterPill), findsNothing);
    expect(find.text(t.matches.confidence.medium), findsNothing);

    await tester.tap(find.text(t.matches.tabs.tomorrow));
    await tester.pumpAndSettle();
    expect(find.text(t.matches.badge.limitedData), findsNothing);
    expect(find.text(t.matches.confidence.high), findsOneWidget);
  });
}
