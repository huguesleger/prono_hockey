import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/outcome_score_tile.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/scores_section.dart';

import 'fixtures.dart';

void main() {
  testWidgets('affiche le score le plus probable de chaque issue et met le prono en avant', (tester) async {
    final match = sampleMatch(id: 1, start: DateTime.utc(2026, 12, 21, 19));
    final prediction = match.prediction.toNullable()!;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 330,
              child: ScoresSection(match: match, prediction: prediction),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(t.matches.detail.scoreWin(team: match.home.abbrev)), findsOneWidget);
    expect(find.text(t.matches.detail.scoreDraw), findsOneWidget);
    expect(find.text(t.matches.detail.scoreWin(team: match.away.abbrev)), findsOneWidget);
    expect(find.text('3-2'), findsOneWidget);
    expect(find.text('2-2'), findsOneWidget);
    expect(find.text('2-3'), findsOneWidget);
    final picked = tester.widgetList<OutcomeScoreTile>(find.byType(OutcomeScoreTile)).where((tile) => tile.picked);
    expect(picked.map((tile) => '${tile.score.home}-${tile.score.away}'), ['3-2']);
  });
}
