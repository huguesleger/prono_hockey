import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';

class FactorsSection extends StatelessWidget {
  const FactorsSection({super.key, required this.match, required this.prediction});

  final HockeyMatch match;
  final Prediction prediction;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.factors,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FactorRow(team: match.home, factors: prediction.homeFactors),
        const SizedBox(height: AppSpacing.s),
        _FactorRow(team: match.away, factors: prediction.awayFactors),
        if (prediction.neutralSite) ...[
          const SizedBox(height: AppSpacing.s),
          Text(t.matches.detail.neutralSite, style: AppTypo.body),
        ],
      ],
    ),
  );
}

class _FactorRow extends StatelessWidget {
  const _FactorRow({required this.team, required this.factors});

  final Team team;
  final SideFactors factors;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: AppSpacing.xl + AppSpacing.m,
        child: Text(team.abbrev, style: AppTypo.caption),
      ),
      Expanded(
        child: Text(
          factors.backToBack ? t.matches.detail.backToBack : t.matches.detail.rest(days: factors.restDays),
          style: AppTypo.itemTitle.copyWith(color: factors.backToBack ? AppColors.confidenceMedium : AppColors.text),
        ),
      ),
    ],
  );
}
