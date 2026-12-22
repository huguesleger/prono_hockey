import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';

class ModeSection extends StatelessWidget {
  const ModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = t.settings.mode;
    return SectionCard(
      title: mode.title,
      child: Column(
        children: [
          _ModeRow(label: mode.success, hint: mode.successHint, selected: true),
          const SizedBox(height: AppSpacing.s),
          _ModeRow(label: mode.value, hint: mode.valueHint, selected: false),
        ],
      ),
    );
  }
}

class _ModeRow extends StatelessWidget {
  const _ModeRow({required this.label, required this.hint, required this.selected});

  final String label;
  final String hint;
  final bool selected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        selected ? LucideIcons.circleDot : LucideIcons.circle,
        size: AppSize.iconLarge,
        color: selected ? AppColors.ice : AppColors.textSecondary,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypo.itemTitle.copyWith(color: selected ? AppColors.text : AppColors.textSecondary)),
            Text(hint, style: AppTypo.caption),
          ],
        ),
      ),
    ],
  );
}
