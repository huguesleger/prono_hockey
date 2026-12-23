import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';

class PerformanceHeader extends StatelessWidget {
  const PerformanceHeader({super.key, required this.league, required this.onLeague});

  final League league;
  final ValueChanged<League> onLeague;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(t.performance.title, style: AppTypo.displayTitle),
      const SizedBox(height: AppSpacing.xxs),
      Text(t.performance.subtitle, style: AppTypo.body),
      const SizedBox(height: AppSpacing.m),
      Row(
        children: [
          FilterPill(label: t.matches.filter.nhl, selected: league is Nhl, onTap: () => onLeague(const Nhl())),
          const SizedBox(width: AppSpacing.s),
          FilterPill(label: t.matches.filter.magnus, selected: league is Magnus, onTap: () => onLeague(const Magnus())),
          const SizedBox(width: AppSpacing.s),
          FilterPill(label: t.matches.filter.del, selected: league is Del, onTap: () => onLeague(const Del())),
        ],
      ),
    ],
  );
}
