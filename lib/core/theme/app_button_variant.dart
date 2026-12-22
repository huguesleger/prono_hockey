import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';

sealed class AppButtonVariant {
  const AppButtonVariant();

  ButtonStyle get style => FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
    elevation: 0,
    backgroundColor: background,
    foregroundColor: foreground,
    disabledBackgroundColor: background.withValues(alpha: 0.45),
    disabledForegroundColor: foreground.withValues(alpha: 0.6),
    textStyle: AppTypo.button.copyWith(fontSize: 16),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.fieldBorder),
  );

  Color get background => switch (this) {
    AppButtonPrimary() => AppColors.ice,
    AppButtonTonal() => AppColors.surfaceHigh,
    AppButtonGhost() => Colors.transparent,
  };

  Color get foreground => switch (this) {
    AppButtonPrimary() => AppColors.background,
    AppButtonTonal() => AppColors.text,
    AppButtonGhost() => AppColors.textSecondary,
  };
}

class AppButtonPrimary extends AppButtonVariant {
  const AppButtonPrimary();
}

class AppButtonTonal extends AppButtonVariant {
  const AppButtonTonal();
}

class AppButtonGhost extends AppButtonVariant {
  const AppButtonGhost();
}
