import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';

class InfoBadge extends StatelessWidget {
  const InfoBadge({super.key, required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: AppRadius.chipBorder),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSize.icon - 4, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: AppTypo.caption.copyWith(color: color)),
        ],
      ),
    ),
  );
}
