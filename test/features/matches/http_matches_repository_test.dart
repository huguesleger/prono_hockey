import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/data/http_matches_repository.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';

import 'fixtures.dart';

class _MockCache extends Mock implements LocalFeedCache {}

void main() {
  late _MockCache cache;

  HttpMatchesRepository repository(http.Client client) => HttpMatchesRepository(
    remote: RemoteFeedSource(baseUrl: 'https://data.test', client: client),
    cache: cache,
  );

  MatchFeed feedOf(Either<Failure, MatchFeed> result) => result.match((f) => fail('$f'), (feed) => feed);

  setUp(() {
    cache = _MockCache();
    when(() => cache.save(any(), any())).thenReturn(TaskEither.right(unit));
    when(() => cache.read(any())).thenReturn(TaskEither.right(const None()));
  });

  test('lit le JSON publié par le job et le met en cache', () async {
    final body = upcomingFixture();
    final client = MockClient((request) async => http.Response(body, 200));

    final feed = feedOf(await repository(client).loadUpcoming().run());

    expect(feed.fromCache, isFalse);
    expect(feed.matches, isNotEmpty);
    expect(feed.matches.any((m) => m.league is Magnus && m.limitedData), isTrue);
    final predicted = feed.matches.firstWhere((m) => m.prediction.isSome()).prediction.toNullable()!;
    final p = predicted.probabilities;
    expect(p.home + p.draw + p.away, closeTo(1, 0.01));
    expect(predicted.confidence, isA<Confidence>());
    final withScorers = feed.matches.firstWhere((m) => m.scorers.isNotEmpty);
    expect(withScorers.scorers.length, greaterThanOrEqualTo(5));
    expect(withScorers.scorers.first.probability, greaterThan(withScorers.scorers.last.probability));
    expect(withScorers.scorers.first.scored.isNone(), isTrue);
    final scores = feed.matches.firstWhere((m) => m.id == 2026020590).prediction.toNullable()!.outcomeScores;
    expect(
      scores,
      const Some(
        OutcomeScores(
          home: ScoreLine(home: 3, away: 2, probability: 0.0544),
          draw: ScoreLine(home: 2, away: 2, probability: 0.0731),
          away: ScoreLine(home: 2, away: 3, probability: 0.0398),
        ),
      ),
    );
    expect(
      feed.matches
          .where((m) => m.id != 2026020590)
          .every((m) => m.prediction.match(() => true, (p) => p.outcomeScores.isNone())),
      isTrue,
    );
    verify(() => cache.save('upcoming.json', body)).called(1);
  });

  test('sans réseau, relit le cache local', () async {
    when(() => cache.read(any())).thenReturn(TaskEither.right(Some(upcomingFixture())));
    final client = MockClient((_) async => throw http.ClientException('offline'));

    final feed = feedOf(await repository(client).loadUpcoming().run());

    expect(feed.fromCache, isTrue);
    expect(feed.matches, isNotEmpty);
  });

  test('sans réseau ni cache, renvoie une erreur réseau', () async {
    final client = MockClient((_) async => throw http.ClientException('offline'));

    final result = await repository(client).loadUpcoming().run();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('refuse un format plus récent que celui que l\'app connaît', () async {
    final body = upcomingFixture().replaceFirst('"schema_version":1', '"schema_version":99');
    final client = MockClient((_) async => http.Response(body, 200));

    final result = await repository(client).loadUpcoming().run();

    expect(result.getLeft().toNullable(), isA<DataFormatFailure>());
  });
}
