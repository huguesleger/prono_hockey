import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';
import 'package:prono_hockey/features/performance/domain/entity/history_entry.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry});

  static const dateWidth = 56.0;

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
    child: Row(
      children: [
        Icon(
          entry.pickHit ? LucideIcons.circleCheck : LucideIcons.circleX,
          size: AppSize.iconLarge,
          color: entry.pickHit ? AppColors.success : AppColors.error,
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: dateWidth,
          child: Text(Formatters.shortDate(entry.start), style: AppTypo.caption),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.home.abbrev} ${entry.home60}-${entry.away60} ${entry.away.abbrev}',
                style: AppTypo.itemTitle,
              ),
              Text(
                t.performance.history.pick(
                  code: entry.pick.code,
                  probability: Formatters.percent(entry.probabilities.of(entry.pick)),
                ),
                style: AppTypo.caption.copyWith(color: entry.pick.color),
              ),
            ],
          ),
        ),
        if (entry.replay) Text(t.performance.history.replayed, style: AppTypo.caption.copyWith(fontSize: 10)),
      ],
    ),
  );
}
