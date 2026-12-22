import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/widgets/error/error_view.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/presentation/cubit/performance_cubit.dart';
import 'package:prono_hockey/features/performance/presentation/cubit/performance_state.dart';
import 'package:prono_hockey/features/performance/presentation/model/performance_bones.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/performance_body.dart';

class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PerformanceCubit>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<PerformanceCubit, PerformanceState>(
          builder: (context, state) => switch (state) {
            PerformanceFailed(:final failure) => ErrorView(failure: failure, onRetry: cubit.load),
            PerformanceLoading(:final bones) => PerformanceBody(
              performance: bones,
              league: const Nhl(),
              loading: true,
              onLeague: (_) {},
              onRefresh: cubit.refresh,
            ),
            final PerformanceLoaded loaded => PerformanceBody(
              performance: loaded.selected.match(PerformanceBones.league, (performance) => performance),
              league: loaded.league,
              loading: false,
              onLeague: cubit.selectLeague,
              onRefresh: cubit.refresh,
            ),
          },
        ),
      ),
    );
  }
}
