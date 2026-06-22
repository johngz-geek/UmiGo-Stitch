// lib/features/shell/presentation/widgets/tab_placeholder.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TabPlaceholder extends StatelessWidget {
  final String title;
  final IconData icon;

  const TabPlaceholder({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(title, style: AppTextStyles.headline),
          const SizedBox(height: 8),
          Text(
            l10n.placeholderNextModule,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
