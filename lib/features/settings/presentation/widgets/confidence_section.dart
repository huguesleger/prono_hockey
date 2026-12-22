import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';

class ConfidenceSection extends StatelessWidget {
  const ConfidenceSection({super.key, required this.settings, required this.onChanged});

  static const levels = [Low(), Medium(), High()];

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  String _label(Confidence level) => switch (level) {
    Low() => t.settings.confidence.low,
    Medium() => t.settings.confidence.medium,
    High() => t.settings.confidence.high,
  };

  @override
  Widget build(BuildContext context) => SectionCard(
    title: t.settings.confidence.title,
    child: Wrap(
      spacing: AppSpacing.s,
      children: levels
          .map(
            (level) => FilterPill(
              label: _label(level),
              selected: settings.minConfidence == level,
              onTap: () => onChanged(settings.copyWith(minConfidence: level)),
            ),
          )
          .toList(),
    ),
  );
}
