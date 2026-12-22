import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/widgets/feedback/show_toast.dart';
import 'package:toastification/toastification.dart';

void showSuccess(BuildContext context, String message) =>
    showToast(context, message, ToastificationType.success, AppColors.success);
