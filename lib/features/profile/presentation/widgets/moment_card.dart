import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/moment_entity.dart';

class MomentCard extends StatelessWidget {
  final MomentEntity moment;

  const MomentCard({super.key, required this.moment});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A24),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                moment.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF2A2A34),
                  child: const Icon(Icons.image, color: Colors.white54),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            moment.caption,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.favorite, color: Colors.red.withValues(alpha: 0.8), size: 14),
              const SizedBox(width: 4),
              Text(
                l10n.likesCount(moment.likes),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chat_bubble_outline, color: Colors.white.withValues(alpha: 0.5), size: 14),
              const SizedBox(width: 4),
              Text(
                l10n.commentsCount(moment.comments),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
