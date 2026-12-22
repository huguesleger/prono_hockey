import 'package:prono_hockey/core/util/safe_cubit.dart';
import 'package:prono_hockey/core/widgets/skeleton/skeleton_effect.dart';

mixin SkeletonLoading<S> on SafeCubit<S> {
  Future<void> _skeletonUntil = Future.value();

  bool isSkeleton(S state);

  void holdSkeleton() => _skeletonUntil = Future.delayed(SkeletonEffect.minimumDuration);

  @override
  void emit(S state) =>
      isSkeleton(this.state) && !isSkeleton(state) ? _skeletonUntil.then((_) => super.emit(state)) : super.emit(state);
}
