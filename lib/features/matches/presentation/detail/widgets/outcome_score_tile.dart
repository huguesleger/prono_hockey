import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';

class OutcomeScoreTile extends StatelessWidget {
  const OutcomeScoreTile({
    super.key,
    required this.label,
    required this.outcome,
    required this.score,
    required this.picked,
  });

  final String label;
  final Outcome outcome;
  final ScoreLine score;
  final bool picked;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: picked ? outcome.color.withValues(alpha: 0.16) : AppColors.surfaceHigh,
      borderRadius: AppRadius.chipBorder,
      border: Border.all(color: picked ? outcome.color : AppColors.surfaceHigh),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: AppSpacing.sm),
      child: Column(
        children: [
          Text(
            label,
            style: AppTypo.caption.copyWith(color: picked ? outcome.color : AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('${score.home}-${score.away}', style: AppTypo.number.copyWith(color: AppColors.text)),
          Text(Formatters.percent(score.probability), style: AppTypo.caption),
        ],
      ),
    ),
  );
}
