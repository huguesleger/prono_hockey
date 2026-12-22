import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_state.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';

import 'fixtures.dart';

class _MockRepository extends Mock implements MatchesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 21, 10);
  final feed = MatchFeed(
    generatedAt: now,
    fromCache: false,
    matches: [
      sampleMatch(id: 1, start: DateTime.utc(2026, 12, 21, 19)),
      sampleMatch(id: 2, start: DateTime.utc(2026, 12, 21, 18), league: const Magnus()),
    ],
  );
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  MatchesCubit build() => MatchesCubit(repository: repository, clock: () => now);

  blocTest<MatchesCubit, MatchesState>(
    'affiche les pronostics une fois chargés',
    setUp: () => when(() => repository.loadUpcoming()).thenReturn(TaskEither.right(feed)),
    build: build,
    act: (cubit) => cubit.load(),
    wait: const Duration(milliseconds: 500),
    expect: () => [isA<MatchesLoading>(), MatchesLoaded(feed: feed, filter: const AllLeagues(), now: now)],
  );

  blocTest<MatchesCubit, MatchesState>(
    'affiche l\'erreur si rien ne peut être lu',
    setUp: () => when(() => repository.loadUpcoming()).thenReturn(TaskEither.left(const NetworkFailure('offline'))),
    build: build,
    act: (cubit) => cubit.load(),
    wait: const Duration(milliseconds: 500),
    expect: () => [isA<MatchesLoading>(), const MatchesFailed(NetworkFailure('offline'))],
  );

  blocTest<MatchesCubit, MatchesState>(
    'un rafraîchissement raté garde les pronostics affichés',
    setUp: () => when(() => repository.loadUpcoming()).thenReturn(TaskEither.left(const NetworkFailure('offline'))),
    build: build,
    seed: () => MatchesLoaded(feed: feed, filter: const OnlyMagnus(), now: now),
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      await cubit.refresh();
    },
    verify: (cubit) => expect(cubit.state, MatchesLoaded(feed: feed, filter: const OnlyMagnus(), now: now)),
  );

  blocTest<MatchesCubit, MatchesState>(
    'le filtre Magnus ne garde que les matchs Magnus',
    build: build,
    seed: () => MatchesLoaded(feed: feed, filter: const AllLeagues(), now: now),
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      cubit.selectFilter(const OnlyMagnus());
    },
    verify: (cubit) => expect((cubit.state as MatchesLoaded).days.today.map((m) => m.id), [2]),
  );
}
