import 'package:flutter/material.dart';
import '../../domain/entities/conversation_entity.dart';

class ConversationListItem extends StatelessWidget {
  final ConversationEntity conversation;
  final VoidCallback onTap;

  const ConversationListItem({super.key, required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFF1A1A24),
            backgroundImage: conversation.avatarUrl != null ? NetworkImage(conversation.avatarUrl!) : null,
            child: conversation.avatarUrl != null
                ? null
                : Icon(Icons.person, color: Colors.white.withValues(alpha: 0.5)),
          ),
          if (conversation.isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFF4ADE80),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0B0B0E), width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        conversation.name,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
      ),
      subtitle: conversation.isVoiceMessage
          ? _VoiceSubtitle(durationSec: conversation.voiceDurationSec ?? 0)
          : Text(
              conversation.lastMessage ?? '',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (conversation.unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${conversation.unreadCount}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}

class _VoiceSubtitle extends StatelessWidget {
  final int durationSec;

  const _VoiceSubtitle({required this.durationSec});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.mic, size: 14, color: Colors.white.withValues(alpha: 0.5)),
        const SizedBox(width: 4),
        _MiniWaveform(),
        const SizedBox(width: 6),
        Text(
          '${durationSec ~/ 60}:${(durationSec % 60).toString().padLeft(2, '0')}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
        ),
      ],
    );
  }
}

class _MiniWaveform extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final heights = [6.0, 10.0, 8.0, 12.0, 7.0, 10.0, 6.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: heights.map((h) {
        return Container(
          width: 2,
          height: h,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }).toList(),
    );
  }
}
