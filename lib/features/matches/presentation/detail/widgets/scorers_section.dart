import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class ScorersSection extends StatelessWidget {
  const ScorersSection({super.key, required this.match});

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.scorers.title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...match.scorers.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s),
            child: ScorerRow(scorer: s, team: match.teamOf(s).abbrev),
          ),
        ),
        Text(t.matches.scorers.rule, style: AppTypo.caption),
      ],
    ),
  );
}

class ScorerRow extends StatelessWidget {
  const ScorerRow({super.key, required this.scorer, required this.team});

  final Scorer scorer;
  final String team;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: AppSpacing.xl + AppSpacing.m,
        child: Text(team, style: AppTypo.caption),
      ),
      Expanded(
        child: Text(scorer.name, style: AppTypo.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      ...scorer.scored.match(
        () => const <Widget>[],
        (scored) => [
          Icon(
            scored ? LucideIcons.circleCheck : LucideIcons.circleX,
            size: AppSize.icon,
            color: scored ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: AppSpacing.s),
        ],
      ),
      Text(
        Formatters.percent(scorer.probability),
        style: AppTypo.number.copyWith(color: scorer.selected ? AppColors.confidenceHigh : AppColors.text),
      ),
    ],
  );
}
