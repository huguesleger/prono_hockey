import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/skeleton/app_skeletonizer.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class MatchesHeader extends StatelessWidget {
  const MatchesHeader({super.key, required this.feed, required this.loading});

  final MatchFeed feed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final time = Formatters.time(feed.generatedAt);
    return Padding(
      padding: AppSpacing.paddingHorizontal.copyWith(top: AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.matches.title, style: AppTypo.displayTitle),
                const SizedBox(height: AppSpacing.xxs),
                Text(t.matches.subtitle, style: AppTypo.body),
              ],
            ),
          ),
          if (feed.fromCache) ...[
            const Icon(LucideIcons.wifiOff, size: AppSize.icon, color: AppColors.confidenceMedium),
            const SizedBox(width: AppSpacing.xs),
          ],
          AppSkeletonizer(
            enabled: loading,
            child: Text(
              feed.fromCache ? t.matches.offline(time: time) : t.matches.updatedAt(time: time),
              style: AppTypo.caption.copyWith(color: feed.fromCache ? AppColors.confidenceMedium : null),
            ),
          ),
        ],
      ),
    );
  }
}
