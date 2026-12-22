import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bet_sheet.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_screen.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';

import '../../helpers/app_scope.dart';
import '../matches/fixtures.dart';

void main() {
  final match = sampleMatch(id: 4, start: DateTime.now().add(const Duration(hours: 5)));

  testWidgets('suivre un pari depuis le détail du match', (tester) async {
    final bets = MemoryBetsRepository();
    await tester.pumpWidget(
      appScope(
        settings: AppSettings.defaults.copyWith(dailyStakeLimit: const Some(20)),
        bets: bets,
        child: MatchDetailScreen(match: match),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(t.bets.track));
    await tester.pumpAndSettle();
    expect(find.byType(BetSheet), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterPill, 'N'));
    await tester.enterText(find.widgetWithText(TextField, t.bets.sheet.odds), '3,9');
    await tester.enterText(find.widgetWithText(TextField, t.bets.sheet.stake), '25');
    await tester.pump();
    expect(find.textContaining('au-dessus de ta limite'), findsOneWidget);

    await tester.tap(find.text(t.bets.sheet.add));
    await tester.pumpAndSettle();

    expect(find.byType(BetSheet), findsNothing);
    expect(bets.bets.single.selection, const PickBet(Draw()));
    expect(bets.bets.single.odds, 3.9);
    expect(bets.bets.single.stake, 25);
  });

  testWidgets('pas de bouton quand le suivi des paris est coupé', (tester) async {
    await tester.pumpWidget(
      appScope(
        settings: AppSettings.defaults.copyWith(betTracking: false),
        child: MatchDetailScreen(match: match),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(t.bets.track), findsNothing);
  });
}
