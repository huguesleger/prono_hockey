import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_pick.dart';

import 'fixtures.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );

  testWidgets('la carte affiche les trois probabilités, le prono et la confiance', (tester) async {
    await pump(
      tester,
      MatchCard(
        match: sampleMatch(id: 1, start: DateTime.utc(2026, 12, 21, 19), confidence: const High()),
        onTap: () {},
      ),
    );

    expect(find.text('1 48 %'), findsOneWidget);
    expect(find.text('N 22 %'), findsOneWidget);
    expect(find.text('2 30 %'), findsOneWidget);
    expect(find.text(t.matches.pick(code: '1')), findsOneWidget);
    expect(find.text(t.matches.confidence.high), findsOneWidget);
    expect(find.text(t.matches.badge.goalieUnconfirmed), findsOneWidget);
  });

  testWidgets('la carte affiche les deux premiers buteurs', (tester) async {
    await pump(
      tester,
      MatchCard(
        match: sampleMatch(
          id: 3,
          start: DateTime.utc(2026, 12, 21, 19),
          scorers: const [
            Scorer(playerId: 1, name: 'Jake Guentzel', teamId: 1, probability: 0.43, scored: None()),
            Scorer(playerId: 2, name: 'Brayden Point', teamId: 1, probability: 0.36, scored: None()),
            Scorer(playerId: 3, name: 'Nikita Kucherov', teamId: 1, probability: 0.35, scored: None()),
          ],
        ),
        onTap: () {},
      ),
    );

    expect(find.text(t.matches.scorers.card(names: 'Guentzel 43 % · Point 36 %')), findsOneWidget);
  });

  testWidgets('un match Magnus porte le badge données limitées', (tester) async {
    await pump(
      tester,
      MatchCard(
        match: sampleMatch(id: 2, start: DateTime.utc(2026, 12, 21, 19), league: const Magnus()),
        onTap: () {},
      ),
    );

    expect(find.text(t.matches.badge.limitedData), findsOneWidget);
    expect(find.text(t.matches.badge.goalieUnconfirmed), findsNothing);
  });

  testWidgets('la ligne du prono tient sur un écran étroit avec la double chance sûre', (tester) async {
    await pump(
      tester,
      Center(
        child: SizedBox(
          width: 330,
          child: MatchCardPick(
            prediction: sampleMatch(
              id: 4,
              start: DateTime.utc(2026, 12, 21, 19),
              doubleChanceSafe: true,
            ).prediction.toNullable()!,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(t.matches.doubleChanceSafe(code: '1N')), findsOneWidget);
  });
}
