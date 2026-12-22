import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/team_logo.dart';
import 'package:prono_hockey/features/selection/presentation/model/daily_selection.dart';

class SelectionScorerTile extends StatelessWidget {
  const SelectionScorerTile({super.key, required this.selected, required this.onTap});

  final SelectedScorer selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final match = selected.match;
    final scorer = selected.scorer;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.fieldBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: Row(
          children: [
            TeamLogo(team: match.teamOf(scorer)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scorer.name, style: AppTypo.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    '${Formatters.time(match.start)} · '
                    '${t.selection.vs(away: match.away.abbrev, home: match.home.abbrev)}',
                    style: AppTypo.body,
                  ),
                ],
              ),
            ),
            Text(
              Formatters.percent(scorer.probability),
              style: AppTypo.number.copyWith(color: AppColors.confidenceHigh),
            ),
          ],
        ),
      ),
    );
  }
}
