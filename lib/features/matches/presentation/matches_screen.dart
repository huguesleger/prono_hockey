import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/widgets/error/error_view.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_state.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/matches_body.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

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
            MatchesLoading(:final bones, :final days) => MatchesBody(
              feed: bones,
              days: days,
              filter: const AllLeagues(),
              showFilter: settings.followsSeveral,
              loading: true,
              onFilter: (_) {},
              onRefresh: cubit.refresh,
            ),
            MatchesLoaded(:final feed, :final filter, :final now) => MatchesBody(
              feed: feed,
              days: MatchDays.build(feed.matches.where(settings.shows).toList(), filter, now),
              filter: filter,
              showFilter: settings.followsSeveral,
              loading: false,
              onFilter: cubit.selectFilter,
              onRefresh: cubit.refresh,
            ),
          },
        ),
      ),
    );
  }
}
