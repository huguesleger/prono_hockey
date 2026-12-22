import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/presentation/model/amount_parser.dart';
import 'package:prono_hockey/features/bets/presentation/model/bets_summary.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class BetsSummaryCard extends StatelessWidget {
  const BetsSummaryCard({super.key, required this.summary});

  final BetsSummary summary;

  String _percent(Option<double> value) => value.match(() => t.bets.summary.none, Formatters.percent);

  Widget _figure(String label, String value, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypo.caption),
        Text(value, style: AppTypo.bigNumber.copyWith(color: color)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final profitColor = summary.profit > 0
        ? AppColors.success
        : summary.profit < 0
        ? AppColors.error
        : AppColors.text;
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _figure(t.bets.summary.profit, AmountParser.money(summary.profit), profitColor),
                _figure(t.bets.summary.roi, _percent(summary.roi), profitColor),
                _figure(t.bets.summary.hitRate, _percent(summary.hitRate), AppColors.text),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              '${t.bets.summary.staked(amount: AmountParser.money(summary.staked))} · '
              '${t.bets.summary.pending(amount: AmountParser.money(summary.pending))}',
              style: AppTypo.caption,
            ),
          ],
        ),
      ),
    );
  }
}
