import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/widgets/error/error_view.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_state.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';
import 'package:prono_hockey/features/selection/presentation/model/daily_selection.dart';
import 'package:prono_hockey/features/selection/presentation/widgets/selection_body.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';

class SelectionScreen extends StatelessWidget {
  const SelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MatchesCubit>();
    final settings = context.watch<SettingsCubit>().state.settings;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<MatchesCubit, MatchesState>(
          builder: (context, state) => switch (state) {
            MatchesFailed(:final failure) => ErrorView(failure: failure, onRetry: cubit.load),
            MatchesLoading(:final days, :final now) => SelectionBody(
              selection: DailySelection.of(days, now),
              loading: true,
              onRefresh: cubit.refresh,
            ),
            MatchesLoaded(:final feed, :final now) => SelectionBody(
              selection: DailySelection.of(
                MatchDays.build(feed.matches.where(settings.shows).toList(), const AllLeagues(), now),
                now,
              ),
              loading: false,
              onRefresh: cubit.refresh,
            ),
          },
        ),
      ),
    );
  }
}
