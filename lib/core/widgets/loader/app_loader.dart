import 'dart:math';

import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';

class AppLoader extends StatefulWidget {
  const AppLoader({super.key});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Opacity(
            opacity: 0.35 + 0.65 * (0.5 + 0.5 * sin(2 * pi * (_controller.value - i / 3))),
            child: const SizedBox.square(
              dimension: AppSpacing.s + AppSpacing.xxs,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.ice, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
