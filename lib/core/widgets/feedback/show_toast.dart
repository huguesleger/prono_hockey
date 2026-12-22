import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:toastification/toastification.dart';

void showToast(BuildContext context, String message, ToastificationType type, Color color) {
  toastification
    ..dismissAll(delayForAnimation: false)
    ..show(
      context: context,
      type: type,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 3),
      primaryColor: color,
      backgroundColor: AppColors.surfaceHigh,
      foregroundColor: AppColors.text,
      borderSide: const BorderSide(color: AppColors.line),
      borderRadius: AppRadius.fieldBorder,
      title: Text(message, maxLines: 3, style: AppTypo.itemTitle),
      showProgressBar: false,
      closeOnClick: true,
      dragToClose: true,
    );
}
