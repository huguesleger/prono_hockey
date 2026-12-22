import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/theme/app_button_variant.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';

class AppButton extends StatelessWidget {
  const AppButton._({required this.variant, required this.label, required this.onPressed, this.icon = const None()});

  factory AppButton.primary({
    required String label,
    required Option<VoidCallback> onPressed,
    Option<Widget> icon = const None(),
  }) => AppButton._(variant: const AppButtonPrimary(), label: label, onPressed: onPressed, icon: icon);

  factory AppButton.tonal({
    required String label,
    required Option<VoidCallback> onPressed,
    Option<Widget> icon = const None(),
  }) => AppButton._(variant: const AppButtonTonal(), label: label, onPressed: onPressed, icon: icon);

  factory AppButton.ghost({required String label, required Option<VoidCallback> onPressed}) =>
      AppButton._(variant: const AppButtonGhost(), label: label, onPressed: onPressed);

  final AppButtonVariant variant;
  final String label;
  final Option<VoidCallback> onPressed;
  final Option<Widget> icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: variant.style,
      onPressed: onPressed.toNullable(),
      child: icon.match(
        () => Text(label),
        (icon) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(label)),
          ],
        ),
      ),
    ),
  );
}
