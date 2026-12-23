import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';

class LeagueFilterBar extends StatelessWidget {
  const LeagueFilterBar({super.key, required this.selected, required this.onSelected});

  final LeagueFilter selected;
  final ValueChanged<LeagueFilter> onSelected;

  String _label(LeagueFilter filter) => switch (filter) {
    AllLeagues() => t.matches.filter.all,
    OnlyNhl() => t.matches.filter.nhl,
    OnlyMagnus() => t.matches.filter.magnus,
    OnlyDel() => t.matches.filter.del,
  };

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.centerLeft,
    padding: AppSpacing.paddingHorizontal.copyWith(top: AppSpacing.m),
    child: Wrap(
      alignment: WrapAlignment.start,
      spacing: AppSpacing.s,
      children: LeagueFilter.values
          .map(
            (filter) =>
                FilterPill(label: _label(filter), selected: filter == selected, onTap: () => onSelected(filter)),
          )
          .toList(),
    ),
  );
}
