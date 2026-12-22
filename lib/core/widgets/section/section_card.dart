import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: AppSpacing.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypo.sectionTitle),
          if (subtitle case final String text) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(text, style: AppTypo.caption),
          ],
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    ),
  );
}
