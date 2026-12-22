import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/skeleton/app_skeletonizer.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_page_route.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card.dart';

class MatchesTab extends StatelessWidget {
  const MatchesTab({super.key, required this.matches, required this.loading, required this.onRefresh});

  final List<HockeyMatch> matches;
  final bool loading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: matches.isEmpty && !loading
        ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.paddingAll.copyWith(top: AppSpacing.xl * 2),
            children: [
              const Icon(LucideIcons.calendarClock, size: AppSize.logoLarge, color: AppColors.textSecondary),
              const SizedBox(height: AppSpacing.m),
              Text(t.matches.empty, style: AppTypo.body, textAlign: TextAlign.center),
            ],
          )
        : AppSkeletonizer(
            enabled: loading,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.paddingAll,
              itemCount: matches.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => MatchCard(
                match: matches[index],
                onTap: () => Navigator.of(context).push(MatchDetailPageRoute.route(matches[index])),
              ),
            ),
          ),
  );
}
