// lib/config/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF7f13ec);
  static const Color secondary = Color(0xFFF97316);
  static const Color secondaryDark = Color(0xFFff6b00);

  // Backgrounds
  static const Color bgDark = Color(0xFF0b0f19);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardSurface = Color(0xFF2D3748);
  static const Color spaceBlack = Color(0xFF05060E);

  // Text
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFad92c9);

  // Borders
  static const Color borderDark = Color(0xFF4d3267);

  // Semantic
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient voiceGradient = LinearGradient(
    colors: [Color(0xFF4f46e5), Color(0xFF818cf8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient partyGradient = LinearGradient(
    colors: [Color(0xFFdb2777), Color(0xFFf472b6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
