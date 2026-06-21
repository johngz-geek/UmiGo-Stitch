// lib/shared/widgets/ug_button.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

enum UgButtonVariant { primary, secondary, outlined, gradient }

class UgButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final UgButtonVariant variant;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;

  const UgButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = UgButtonVariant.primary,
    this.isLoading = false,
    this.width,
    this.height = 48,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: _foregroundColor),
                const SizedBox(width: 8),
              ],
              Text(text, style: AppTextStyles.button),
            ],
          );

    return SizedBox(
      width: width,
      height: height,
      child: switch (variant) {
        UgButtonVariant.gradient => _GradientButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        UgButtonVariant.outlined => OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        UgButtonVariant.secondary => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cardSurface,
              foregroundColor: AppColors.textPrimary,
            ),
            child: child,
          ),
        _ => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
      },
    );
  }

  Color get _foregroundColor => variant == UgButtonVariant.outlined
      ? AppColors.textPrimary
      : Colors.white;
}

class _GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const _GradientButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: child,
      ),
    );
  }
}
