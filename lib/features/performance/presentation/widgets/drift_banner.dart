import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/performance/domain/entity/drift.dart';

class DriftBanner extends StatelessWidget {
  const DriftBanner({super.key, required this.drift});

  final Drift drift;

  String get _text => drift.announced
      .flatMap((announced) => drift.observed.map((observed) => (announced, observed)))
      .match(
        () => t.performance.drift.waiting(count: drift.matches),
        (values) => (drift.alert ? t.performance.drift.alert : t.performance.drift.ok)(
          observed: Formatters.percent(values.$2),
          announced: Formatters.percent(values.$1),
          count: drift.matches,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final color = drift.alert ? AppColors.error : AppColors.textSecondary;
    return DecoratedBox(
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: AppRadius.fieldBorder),
      child: Padding(
        padding: AppSpacing.card,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(drift.alert ? LucideIcons.triangleAlert : LucideIcons.activity, size: AppSize.iconLarge, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(_text, style: AppTypo.body.copyWith(color: drift.alert ? AppColors.text : null)),
            ),
          ],
        ),
      ),
    );
  }
}
