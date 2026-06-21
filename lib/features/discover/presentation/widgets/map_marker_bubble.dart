// lib/features/discover/presentation/widgets/map_marker_bubble.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';

class MapMarkerBubble extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isLive;
  final VoidCallback? onTap;

  const MapMarkerBubble({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    this.isLive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isLive) ...[
                  const SizedBox(width: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Triangle pointer
          Container(
            width: 0,
            height: 0,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  width: 6,
                  color: color.withValues(alpha: 0.9),
                ),
                left: const BorderSide(width: 5, color: Colors.transparent),
                right: const BorderSide(width: 5, color: Colors.transparent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MapUserAvatarMarker extends StatelessWidget {
  final String? imageUrl;
  final bool isOnline;
  final VoidCallback? onTap;

  const MapUserAvatarMarker({
    super.key,
    this.imageUrl,
    this.isOnline = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipOval(
              child: imageUrl != null
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallback(),
                    )
                  : _fallback(),
            ),
          ),
          if (isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.bgDark,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: const Color(0xFF1E293B),
      child: Icon(
        Icons.person,
        size: 20,
        color: Colors.white.withValues(alpha: 0.5),
      ),
    );
  }
}
