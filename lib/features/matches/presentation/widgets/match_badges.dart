import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/info_badge.dart';

class MatchBadges extends StatelessWidget {
  const MatchBadges({super.key, required this.match});

  final HockeyMatch match;

  List<Widget> get _badges => match.prediction.match(
    () => const [],
    (p) => [
      InfoBadge(label: p.confidence.label, color: p.confidence.color, icon: LucideIcons.gauge),
      if (match.league is Nhl && !p.goaliesConfirmed && match.status is Upcoming)
        InfoBadge(
          label: t.matches.badge.goalieUnconfirmed,
          color: AppColors.confidenceMedium,
          icon: LucideIcons.shieldQuestionMark,
        ),
      if (match.limitedData)
        InfoBadge(label: t.matches.badge.limitedData, color: AppColors.textSecondary, icon: LucideIcons.database),
      if (p.modelsDisagree)
        InfoBadge(label: t.matches.badge.modelsDisagree, color: AppColors.away, icon: LucideIcons.split),
    ],
  );

  @override
  Widget build(BuildContext context) => Wrap(spacing: AppSpacing.s, runSpacing: AppSpacing.s, children: _badges);
}
