import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/feedback/show_failure.dart';
import 'package:prono_hockey/core/widgets/feedback/show_success.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_state.dart';
import 'package:prono_hockey/features/home/presentation/home_tab.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:prono_hockey/features/matches/presentation/cubit/matches_state.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeTab _tab = const MatchesTabItem();

  void _settle(BuildContext context, MatchesState state) => switch (state) {
    MatchesLoaded(:final feed) => context.read<BetsCubit>().settleWith(feed.matches),
    MatchesLoading() || MatchesFailed() => null,
  };

  void _feedback(BuildContext context, BetsState state) => state.feedback.match(() {}, (feedback) {
    switch (feedback) {
      case BetAdded():
        showSuccess(context, t.bets.added);
      case BetsSaveFailed(:final failure):
        showFailure(context, failure);
    }
  });

  @override
  Widget build(BuildContext context) {
    final tabs = HomeTab.visible(betTracking: context.watch<SettingsCubit>().state.settings.betTracking);
    final index = tabs.indexWhere((tab) => tab.runtimeType == _tab.runtimeType);
    final current = index < 0 ? 0 : index;
    return MultiBlocListener(
      listeners: [
        BlocListener<MatchesCubit, MatchesState>(listener: _settle),
        BlocListener<BetsCubit, BetsState>(
          listenWhen: (previous, current) => current.feedback != previous.feedback && current.feedback.isSome(),
          listener: _feedback,
        ),
        BlocListener<BetsCubit, BetsState>(
          listenWhen: (previous, current) => !previous.loaded && current.loaded,
          listener: (context, _) => _settle(context, context.read<MatchesCubit>().state),
        ),
      ],
      child: Scaffold(
        body: IndexedStack(index: current, children: tabs.map((tab) => tab.screen).toList()),
        bottomNavigationBar: NavigationBar(
          selectedIndex: current,
          onDestinationSelected: (i) => setState(() => _tab = tabs[i]),
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.ice.withValues(alpha: 0.18),
          labelTextStyle: WidgetStatePropertyAll(AppTypo.caption.copyWith(color: AppColors.text)),
          destinations: tabs.map((tab) => NavigationDestination(icon: Icon(tab.icon), label: tab.label)).toList(),
        ),
      ),
    );
  }
}
