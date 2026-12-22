import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/skeleton/app_skeletonizer.dart';
import 'package:prono_hockey/features/selection/presentation/model/daily_selection.dart';
import 'package:prono_hockey/features/selection/presentation/widgets/selection_day_section.dart';

class SelectionBody extends StatelessWidget {
  const SelectionBody({super.key, required this.selection, required this.loading, required this.onRefresh});

  final DailySelection selection;
  final bool loading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.paddingAll,
      children: [
        Text(t.selection.title, style: AppTypo.displayTitle),
        const SizedBox(height: AppSpacing.xxs),
        Text(t.selection.subtitle, style: AppTypo.body),
        const SizedBox(height: AppSpacing.l),
        AppSkeletonizer(
          enabled: loading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectionDaySection(title: t.matches.tabs.today, day: selection.today),
              const SizedBox(height: AppSpacing.sm),
              SelectionDaySection(title: t.matches.tabs.tomorrow, day: selection.tomorrow),
            ],
          ),
        ),
      ],
    ),
  );
}
