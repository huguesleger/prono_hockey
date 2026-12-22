import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/bets/presentation/bets_screen.dart';
import 'package:prono_hockey/features/matches/presentation/matches_screen.dart';
import 'package:prono_hockey/features/performance/presentation/performance_screen.dart';
import 'package:prono_hockey/features/selection/presentation/selection_screen.dart';
import 'package:prono_hockey/features/settings/presentation/settings_screen.dart';

sealed class HomeTab {
  const HomeTab();

  static List<HomeTab> visible({required bool betTracking}) => [
    const MatchesTabItem(),
    const SelectionTabItem(),
    const PerformanceTabItem(),
    if (betTracking) const BetsTabItem(),
    const SettingsTabItem(),
  ];

  String get label => switch (this) {
    MatchesTabItem() => t.home.matches,
    SelectionTabItem() => t.home.selection,
    PerformanceTabItem() => t.home.performance,
    BetsTabItem() => t.home.bets,
    SettingsTabItem() => t.home.settings,
  };

  IconData get icon => switch (this) {
    MatchesTabItem() => LucideIcons.listChecks,
    SelectionTabItem() => LucideIcons.star,
    PerformanceTabItem() => LucideIcons.chartLine,
    BetsTabItem() => LucideIcons.wallet,
    SettingsTabItem() => LucideIcons.settings,
  };

  Widget get screen => switch (this) {
    MatchesTabItem() => const MatchesScreen(),
    SelectionTabItem() => const SelectionScreen(),
    PerformanceTabItem() => const PerformanceScreen(),
    BetsTabItem() => const BetsScreen(),
    SettingsTabItem() => const SettingsScreen(),
  };
}

class MatchesTabItem extends HomeTab {
  const MatchesTabItem();
}

class SelectionTabItem extends HomeTab {
  const SelectionTabItem();
}

class PerformanceTabItem extends HomeTab {
  const PerformanceTabItem();
}

class BetsTabItem extends HomeTab {
  const BetsTabItem();
}

class SettingsTabItem extends HomeTab {
  const SettingsTabItem();
}
