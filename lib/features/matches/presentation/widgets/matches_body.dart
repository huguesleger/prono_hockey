import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/league_filter_bar.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/matches_header.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/matches_tab.dart';

class MatchesBody extends StatelessWidget {
  const MatchesBody({
    super.key,
    required this.feed,
    required this.days,
    required this.filter,
    required this.showFilter,
    required this.loading,
    required this.onFilter,
    required this.onRefresh,
  });

  final MatchFeed feed;
  final MatchDays days;
  final LeagueFilter filter;
  final bool showFilter;
  final bool loading;
  final ValueChanged<LeagueFilter> onFilter;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(
      children: [
        MatchesHeader(feed: feed, loading: loading),
        if (showFilter) LeagueFilterBar(selected: filter, onSelected: onFilter),
        const SizedBox(height: AppSpacing.s),
        TabBar(
          tabs: [
            Tab(text: t.matches.tabs.today),
            Tab(text: t.matches.tabs.tomorrow),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              MatchesTab(matches: days.today, loading: loading, onRefresh: onRefresh),
              MatchesTab(matches: days.tomorrow, loading: loading, onRefresh: onRefresh),
            ],
          ),
        ),
      ],
    ),
  );
}
