import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/performance/data/http_performance_repository.dart';
import 'package:prono_hockey/features/performance/presentation/cubit/performance_cubit.dart';
import 'package:prono_hockey/features/performance/presentation/performance_screen.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/history_tile.dart';

class _MockCache extends Mock implements LocalFeedCache {}

void main() {
  testWidgets('affiche les taux, la calibration et l\'historique par ligue', (tester) async {
    final body = File('test/fixtures/performance.json').readAsStringSync();
    final cache = _MockCache();
    when(() => cache.save(any(), any())).thenReturn(TaskEither.right(unit));
    final repository = HttpPerformanceRepository(
      remote: RemoteFeedSource(baseUrl: 'https://data.test', client: MockClient((_) async => http.Response(body, 200))),
      cache: cache,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => PerformanceCubit(repository: repository)..load(),
          child: const PerformanceScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text(t.performance.rates.title), findsOneWidget);
    expect(find.text(t.performance.scorers.title), findsOneWidget);
    await tester.scrollUntilVisible(find.text(t.performance.calibration.title), 300);
    await tester.scrollUntilVisible(find.byType(HistoryTile).first, 300);
    expect(find.text(t.performance.history.replayed), findsWidgets);

    await tester.scrollUntilVisible(find.widgetWithText(FilterPill, t.matches.filter.magnus), -300);
    await tester.tap(find.widgetWithText(FilterPill, t.matches.filter.magnus));
    await tester.pumpAndSettle();
    expect(find.text(t.performance.scorers.title), findsNothing);
  });
}
