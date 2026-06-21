// lib/shared/widgets/ug_card.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class UgCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool hasGradientBorder;
  final VoidCallback? onTap;

  const UgCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.hasGradientBorder = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: hasGradientBorder
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1)
            : null,
      ),
      child: child,
    );

    if (hasGradientBorder) {
      content = Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(21),
        ),
        child: content,
      );
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: content,
      );
    }

    return content;
  }
}
