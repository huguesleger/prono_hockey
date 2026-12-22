import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/widgets/skeleton/skeleton_effect.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => Skeletonizer(
    enabled: enabled,
    effect: SkeletonEffect.shimmer,
    ignorePointers: true,
    textBoneBorderRadius: TextBoneBorderRadius(AppRadius.chipBorder),
    child: child,
  );
}
