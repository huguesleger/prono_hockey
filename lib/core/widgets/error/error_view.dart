import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_button.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/error/error_content.dart';

class ErrorView extends StatelessWidget {
  ErrorView({super.key, required Failure failure, required this.onRetry}) : content = failure.errorContent;

  final ErrorContent content;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: AppSpacing.paddingAll,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Icon(LucideIcons.wifiOff, size: AppSize.logoLarge, color: AppColors.textSecondary),
                    const SizedBox(height: AppSpacing.l),
                    Text(content.title, style: AppTypo.displayTitle, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.m),
                    Text(content.message, style: AppTypo.body, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
          AppButton.primary(
            label: t.common.errorPage.retry,
            icon: const Some(Icon(LucideIcons.rotateCw, size: AppSize.iconLarge)),
            onPressed: Some(onRetry),
          ),
          if (Navigator.of(context).canPop()) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton.ghost(label: t.common.errorPage.back, onPressed: Some(Navigator.of(context).pop)),
          ],
        ],
      ),
    ),
  );
}
