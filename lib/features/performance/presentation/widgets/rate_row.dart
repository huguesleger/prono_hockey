import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/performance/domain/entity/hit_rate.dart';

class RateRow extends StatelessWidget {
  const RateRow({super.key, required this.label, required this.rate, this.color = AppColors.text});

  static const valueWidth = 96.0;

  final String label;
  final HitRate rate;
  final Color color;

  String _value(Option<double> value) => value.match(() => t.performance.rates.none, Formatters.percent);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypo.itemTitle.copyWith(color: color)),
              Text(t.performance.rates.matches(count: rate.matches), style: AppTypo.caption),
            ],
          ),
        ),
        SizedBox(
          width: valueWidth,
          child: Text(_value(rate.pickRate), style: AppTypo.number, textAlign: TextAlign.end),
        ),
        SizedBox(
          width: valueWidth,
          child: Text(_value(rate.doubleChanceRate), style: AppTypo.number, textAlign: TextAlign.end),
        ),
      ],
    ),
  );
}

class RateHeader extends StatelessWidget {
  const RateHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label.toUpperCase(), style: AppTypo.caption)),
      for (final column in [t.performance.rates.pick, t.performance.rates.doubleChance])
        SizedBox(
          width: RateRow.valueWidth,
          child: Text(column.toUpperCase(), style: AppTypo.caption, textAlign: TextAlign.end),
        ),
    ],
  );
}
