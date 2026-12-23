import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';

class MatchCardHeader extends StatelessWidget {
  const MatchCardHeader({super.key, required this.match});

  final HockeyMatch match;

  String get _league => switch (match.league) {
    Nhl() => t.matches.filter.nhl,
    Magnus() => t.matches.filter.magnus,
    Del() => t.matches.filter.del,
  };

  String get _night {
    final (from, to) = Formatters.nightOf(match.start, short: true);
    return t.matches.night(from: from, to: to);
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(_league.toUpperCase(), style: AppTypo.caption.copyWith(color: AppColors.ice)),
      const SizedBox(width: AppSpacing.s),
      Text(Formatters.time(match.start), style: AppTypo.number.copyWith(fontSize: 16)),
      if (MatchDays.isNight(match)) ...[
        const SizedBox(width: AppSpacing.s),
        const Icon(LucideIcons.moon, size: AppSize.icon - 4, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(_night, style: AppTypo.caption, overflow: TextOverflow.ellipsis),
        ),
      ] else
        const Spacer(),
      switch (match.status) {
        Live() => Text(t.matches.status.live, style: AppTypo.caption.copyWith(color: AppColors.away)),
        Finished() => Text(t.matches.status.finished, style: AppTypo.caption),
        Upcoming() => const SizedBox.shrink(),
      },
    ],
  );
}
