import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/performance/domain/entity/calibration_bin.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';

class CalibrationSection extends StatelessWidget {
  const CalibrationSection({super.key, required this.bins});

  final List<CalibrationBin> bins;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: t.performance.calibration.title,
    subtitle: t.performance.calibration.legend,
    child: Column(children: bins.map((bin) => _BinRow(bin: bin)).toList()),
  );
}

class _BinRow extends StatelessWidget {
  const _BinRow({required this.bin});

  static const labelWidth = 72.0;
  static const valueWidth = 48.0;

  final CalibrationBin bin;

  Widget _bar(double value, Color color) => Row(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: AppRadius.pillBorder,
          child: LinearProgressIndicator(
            value: value,
            minHeight: AppSize.bar - AppSpacing.xs,
            color: color,
            backgroundColor: AppColors.surfaceHigh,
          ),
        ),
      ),
      SizedBox(
        width: valueWidth,
        child: Text(
          Formatters.percent(value),
          style: AppTypo.caption.copyWith(color: color),
          textAlign: TextAlign.end,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        SizedBox(
          width: labelWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.performance.calibration.bin(low: (bin.low * 100).round(), high: (bin.high * 100).round()),
                style: AppTypo.number.copyWith(fontSize: 15),
              ),
              Text(t.performance.calibration.count(count: bin.count), style: AppTypo.caption.copyWith(fontSize: 10)),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              _bar(bin.announced, AppColors.ice),
              const SizedBox(height: AppSpacing.xxs),
              _bar(bin.observed, AppColors.confidenceHigh),
            ],
          ),
        ),
      ],
    ),
  );
}
