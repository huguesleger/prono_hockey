import 'package:flutter/material.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_message.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/widgets/feedback/show_toast.dart';
import 'package:toastification/toastification.dart';

void showFailure(BuildContext context, Failure failure) =>
    showToast(context, failureMessage(failure), ToastificationType.error, AppColors.error);
