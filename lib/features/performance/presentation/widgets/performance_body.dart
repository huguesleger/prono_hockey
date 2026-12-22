import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/skeleton/app_skeletonizer.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/calibration_section.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/drift_banner.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/history_section.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/performance_header.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/rates_section.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/scorers_rate_section.dart';

class PerformanceBody extends StatelessWidget {
  const PerformanceBody({
    super.key,
    required this.performance,
    required this.league,
    required this.loading,
    required this.onLeague,
    required this.onRefresh,
  });

  final LeaguePerformance performance;
  final League league;
  final bool loading;
  final ValueChanged<League> onLeague;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.paddingAll,
      children: [
        PerformanceHeader(league: league, onLeague: onLeague),
        const SizedBox(height: AppSpacing.l),
        AppSkeletonizer(
          enabled: loading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DriftBanner(drift: performance.drift),
              const SizedBox(height: AppSpacing.sm),
              RatesSection(performance: performance),
              const SizedBox(height: AppSpacing.sm),
              if (league is Nhl) ...[
                ScorersRateSection(rate: performance.scorers),
                const SizedBox(height: AppSpacing.sm),
              ],
              CalibrationSection(bins: performance.calibration),
              const SizedBox(height: AppSpacing.sm),
              HistorySection(history: performance.history),
              if (performance.replayedMatches > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(t.performance.replayNote(count: performance.replayedMatches), style: AppTypo.caption),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
