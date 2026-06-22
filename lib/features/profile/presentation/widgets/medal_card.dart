import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/medal_entity.dart';

class MedalCard extends StatelessWidget {
  final MedalEntity medal;

  const MedalCard({super.key, required this.medal});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: medal.isUnlocked
                    ? const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFFF97316)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: medal.isUnlocked ? null : const Color(0xFF2A2A34),
              ),
              padding: const EdgeInsets.all(3),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1A1A24),
                ),
                child: ClipOval(
                  child: Image.network(
                    medal.iconUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.emoji_events,
                      color: medal.isUnlocked
                          ? const Color(0xFF8B5CF6)
                          : Colors.white24,
                      size: 32,
                    ),
                  ),
                ),
              ),
            ),
            if (!medal.isUnlocked)
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.5),
                ),
                child: const Icon(
                  Icons.lock,
                  color: Colors.white54,
                  size: 24,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          medal.name,
          style: TextStyle(
            color: medal.isUnlocked
                ? Colors.white
                : Colors.white.withValues(alpha: 0.4),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        if (!medal.isUnlocked)
          Text(
            l10n.medalLocked,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 10,
            ),
          ),
      ],
    );
  }
}
