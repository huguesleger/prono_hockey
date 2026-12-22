import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';

class FilterPill extends StatelessWidget {
  const FilterPill({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.ice : AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.chipBorder,
      side: BorderSide(color: selected ? AppColors.ice : AppColors.line),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chipBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s + AppSpacing.xxs),
        child: Text(
          label,
          style: AppTypo.itemTitle.copyWith(fontSize: 14, color: selected ? AppColors.background : AppColors.text),
        ),
      ),
    ),
  );
}
