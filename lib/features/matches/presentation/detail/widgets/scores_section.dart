import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class ScoresSection extends StatelessWidget {
  const ScoresSection({super.key, required this.prediction});

  final Prediction prediction;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.scores,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: prediction.topScores.indexed
              .map(
                (entry) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: entry.$1 == 0 ? AppColors.ice.withValues(alpha: 0.16) : AppColors.surfaceHigh,
                    borderRadius: AppRadius.chipBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.s),
                    child: Column(
                      children: [
                        Text('${entry.$2.home}-${entry.$2.away}', style: AppTypo.number),
                        Text(Formatters.percent(entry.$2.probability), style: AppTypo.caption),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            Expanded(child: Text(t.matches.detail.expectedGoals, style: AppTypo.body)),
            Text(
              '${Formatters.decimal(prediction.expectedHome)} – ${Formatters.decimal(prediction.expectedAway)}',
              style: AppTypo.number,
            ),
          ],
        ),
      ],
    ),
  );
}
