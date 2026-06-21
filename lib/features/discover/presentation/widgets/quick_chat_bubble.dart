// lib/features/discover/presentation/widgets/quick_chat_bubble.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';

class QuickChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final String? avatarUrl;
  final String? senderName;
  final DateTime? time;

  const QuickChatBubble({
    super.key,
    required this.text,
    required this.isMe,
    this.avatarUrl,
    this.senderName,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMe) ...[
          _Avatar(avatarUrl: avatarUrl),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isMe
                  ? AppColors.brandGradient
                  : null,
              color: isMe ? null : AppColors.cardSurface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMe ? 18 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 18),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ),
        if (isMe) ...[
          const SizedBox(width: 8),
          _Avatar(avatarUrl: avatarUrl),
        ],
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? avatarUrl;

  const _Avatar({this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: ClipOval(
        child: avatarUrl != null
            ? Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: const Color(0xFF1E293B),
      child: Icon(
        Icons.person,
        size: 16,
        color: Colors.white.withValues(alpha: 0.4),
      ),
    );
  }
}
