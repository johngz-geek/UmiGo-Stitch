import 'package:flutter/material.dart';
import '../../domain/entities/message_entity.dart';
import 'gift_bubble.dart';
import 'image_bubble.dart';
import 'voice_bubble.dart';

class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;
  final VoidCallback? onLongPress;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          _buildContent(context),
          if (message.reactions.isNotEmpty)
            Container(
              margin: EdgeInsets.only(
                left: isMe ? 0 : 12,
                right: isMe ? 12 : 0,
                top: 2,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Wrap(
                spacing: 4,
                children: message.reactions.map((emoji) {
                  return Text(emoji, style: const TextStyle(fontSize: 14));
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.gift:
        return Align(
          alignment: Alignment.center,
          child: GiftBubble(message: message),
        );
      case MessageType.voice:
        return VoiceBubble(message: message, isMe: isMe);
      case MessageType.image:
        return ImageBubble(message: message, isMe: isMe);
      case MessageType.text:
      case MessageType.icebreaker:
        return _TextBubble(message: message, isMe: isMe);
    }
  }
}

class _TextBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const _TextBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.25)
              : const Color(0xFF2A2A35),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: Border.all(
            color: isMe
                ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Text(
          message.content,
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        ),
      ),
    );
  }
}
