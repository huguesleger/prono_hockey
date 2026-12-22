import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/util/safe_cubit.dart';
import 'package:prono_hockey/core/util/skeleton_loading.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/domain/repository/performance_repository.dart';
import 'package:prono_hockey/features/performance/presentation/cubit/performance_state.dart';
import 'package:prono_hockey/features/performance/presentation/model/performance_bones.dart';

class PerformanceCubit extends SafeCubit<PerformanceState> with SkeletonLoading<PerformanceState> {
  PerformanceCubit({required PerformanceRepository repository})
    : _repository = repository,
      super(PerformanceLoading(PerformanceBones.league()));

  final PerformanceRepository _repository;

  @override
  bool isSkeleton(PerformanceState state) => state is PerformanceLoading;

  League get _league => switch (state) {
    PerformanceLoaded(:final league) => league,
    PerformanceLoading() || PerformanceFailed() => const Nhl(),
  };

  Future<Unit> load() {
    emit(PerformanceLoading(PerformanceBones.league()));
    holdSkeleton();
    return refresh();
  }

  Future<Unit> refresh() {
    final league = _league;
    return _repository
        .loadPerformance()
        .match(
          (failure) => switch (state) {
            final PerformanceLoaded loaded => loaded,
            PerformanceLoading() || PerformanceFailed() => PerformanceFailed(failure),
          },
          (report) => PerformanceLoaded(report: report, league: league) as PerformanceState,
        )
        .map(emit)
        .map((_) => unit)
        .run();
  }

  void selectLeague(League league) => switch (state) {
    PerformanceLoaded(:final report) => emit(PerformanceLoaded(report: report, league: league)),
    PerformanceLoading() || PerformanceFailed() => null,
  };
}
