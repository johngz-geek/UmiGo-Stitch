// lib/shared/widgets/ug_gradient_text.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class UgGradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;

  const UgGradientText({
    super.key,
    required this.text,
    this.style,
    this.gradient = AppColors.brandGradient,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? Theme.of(context).textTheme.headlineMedium;

    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      child: Text(
        text,
        style: textStyle?.copyWith(color: Colors.white),
      ),
    );
  }
}
