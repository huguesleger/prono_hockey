import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/util/safe_cubit.dart';
import 'package:prono_hockey/core/util/skeleton_loading.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_state.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/matches_bones.dart';

class MatchesCubit extends SafeCubit<MatchesState> with SkeletonLoading<MatchesState> {
  MatchesCubit({required MatchesRepository repository, DateTime Function() clock = DateTime.now})
    : _repository = repository,
      _clock = clock,
      super(MatchesLoading(bones: MatchesBones.feed(clock()), now: clock()));

  final MatchesRepository _repository;
  final DateTime Function() _clock;

  @override
  bool isSkeleton(MatchesState state) => state is MatchesLoading;

  LeagueFilter get _filter => switch (state) {
    MatchesLoaded(:final filter) => filter,
    MatchesLoading() || MatchesFailed() => const AllLeagues(),
  };

  Future<Unit> load() {
    emit(MatchesLoading(bones: MatchesBones.feed(_clock()), now: _clock()));
    holdSkeleton();
    return refresh();
  }

  Future<Unit> refresh() {
    final filter = _filter;
    return _repository
        .loadUpcoming()
        .match(
          (failure) => switch (state) {
            final MatchesLoaded loaded => loaded,
            MatchesLoading() || MatchesFailed() => MatchesFailed(failure),
          },
          (feed) => MatchesLoaded(feed: feed, filter: filter, now: _clock()) as MatchesState,
        )
        .map(emit)
        .map((_) => unit)
        .run();
  }

  void selectFilter(LeagueFilter filter) => switch (state) {
    final MatchesLoaded loaded => emit(loaded.withFilter(filter)),
    MatchesLoading() || MatchesFailed() => null,
  };
}
