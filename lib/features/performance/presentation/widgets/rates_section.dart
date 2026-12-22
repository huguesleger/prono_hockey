import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/rate_row.dart';

class RatesSection extends StatelessWidget {
  const RatesSection({super.key, required this.performance});

  final LeaguePerformance performance;

  @override
  Widget build(BuildContext context) {
    final rates = t.performance.rates;
    final levels = t.performance.confidence;
    return Column(
      children: [
        SectionCard(
          title: rates.title,
          child: Column(
            children: [
              RateHeader(label: rates.period),
              RateRow(label: rates.last7, rate: performance.last7Days),
              RateRow(label: rates.last30, rate: performance.last30Days),
              RateRow(label: rates.season, rate: performance.season),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          title: levels.title,
          child: Column(
            children: [
              RateHeader(label: rates.season),
              RateRow(label: levels.high, rate: performance.high, color: AppColors.confidenceHigh),
              RateRow(label: levels.medium, rate: performance.medium, color: AppColors.confidenceMedium),
              RateRow(label: levels.low, rate: performance.low, color: AppColors.confidenceLow),
            ],
          ),
        ),
      ],
    );
  }
}
