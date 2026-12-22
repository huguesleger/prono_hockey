import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';

class GoaliesSection extends StatelessWidget {
  const GoaliesSection({super.key, required this.match, required this.prediction});

  final HockeyMatch match;
  final Prediction prediction;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.goalies,
    child: Column(
      children: [
        _GoalieRow(team: match.home, goalie: prediction.homeGoalie),
        const SizedBox(height: AppSpacing.s),
        _GoalieRow(team: match.away, goalie: prediction.awayGoalie),
      ],
    ),
  );
}

class _GoalieRow extends StatelessWidget {
  const _GoalieRow({required this.team, required this.goalie});

  final Team team;
  final Goalie goalie;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: AppSpacing.xl + AppSpacing.m,
        child: Text(team.abbrev, style: AppTypo.caption),
      ),
      Expanded(
        child: Text(goalie.name.match(() => t.matches.detail.goalieUnknown, (name) => name), style: AppTypo.itemTitle),
      ),
      Text(
        goalie.confirmed ? t.matches.detail.goalieConfirmed : t.matches.detail.goalieProbable,
        style: AppTypo.caption.copyWith(
          color: goalie.confirmed ? AppColors.confidenceHigh : AppColors.confidenceMedium,
        ),
      ),
    ],
  );
}
