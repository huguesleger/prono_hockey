import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/data/http_performance_repository.dart';
import 'package:prono_hockey/features/performance/domain/entity/performance_report.dart';

class _MockCache extends Mock implements LocalFeedCache {}

void main() {
  late _MockCache cache;
  final body = File('test/fixtures/performance.json').readAsStringSync();

  HttpPerformanceRepository repository(http.Client client) => HttpPerformanceRepository(
    remote: RemoteFeedSource(baseUrl: 'https://data.test', client: client),
    cache: cache,
  );

  PerformanceReport reportOf(Either<Failure, PerformanceReport> result) =>
      result.match((f) => fail('$f'), (report) => report);

  setUp(() {
    cache = _MockCache();
    when(() => cache.save(any(), any())).thenReturn(TaskEither.right(unit));
    when(() => cache.read(any())).thenReturn(TaskEither.right(const None()));
  });

  test('lit performance.json publié par le job', () async {
    final report = reportOf(
      await repository(MockClient((_) async => http.Response(body, 200))).loadPerformance().run(),
    );

    expect(report.fromCache, isFalse);
    final nhl = report.leagues.firstWhere((l) => l.league is Nhl);
    expect(report.leagues.any((l) => l.league is Magnus), isTrue);
    expect(nhl.season.matches, greaterThan(0));
    expect(nhl.season.pickRate.isSome(), isTrue);
    expect(nhl.replayedMatches, greaterThan(0));
    expect(nhl.calibration, isNotEmpty);
    expect(nhl.history.first.start.isAfter(nhl.history.last.start), isTrue);
    expect(nhl.history.any((e) => e.replay), isTrue);
    verify(() => cache.save('performance.json', body)).called(1);
  });

  test('retombe sur le cache hors ligne', () async {
    when(() => cache.read('performance.json')).thenReturn(TaskEither.right(Some(body)));

    final report = reportOf(
      await repository(MockClient((_) async => throw const SocketException('hors ligne'))).loadPerformance().run(),
    );

    expect(report.fromCache, isTrue);
  });
}
