// lib/features/discover/presentation/widgets/category_chips.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';

class CategoryChipData {
  final String label;
  final IconData icon;
  final Color color;

  const CategoryChipData({
    required this.label,
    required this.icon,
    required this.color,
  });
}

final List<CategoryChipData> _defaultCategories = [
  const CategoryChipData(
    label: 'All',
    icon: Icons.explore,
    color: AppColors.primary,
  ),
  const CategoryChipData(
    label: 'Music',
    icon: Icons.music_note,
    color: Color(0xFFEC4899),
  ),
  const CategoryChipData(
    label: 'Gaming',
    icon: Icons.sports_esports,
    color: Color(0xFF3B82F6),
  ),
  const CategoryChipData(
    label: 'Chat',
    icon: Icons.chat_bubble,
    color: Color(0xFF8B5CF6),
  ),
  const CategoryChipData(
    label: 'Party',
    icon: Icons.celebration,
    color: Color(0xFFF97316),
  ),
];

class CategoryChips extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String>? onSelected;
  final List<CategoryChipData>? categories;

  const CategoryChips({
    super.key,
    this.selectedCategory = 'All',
    this.onSelected,
    this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final items = categories ?? _defaultCategories;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = selectedCategory == item.label;
          return GestureDetector(
            onTap: () => onSelected?.call(item.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [item.color, item.color.withValues(alpha: 0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected ? null : AppColors.cardSurface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? item.color.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
