import 'package:equatable/equatable.dart';

enum MessageType { text, voice, image, gift, icebreaker }
enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;
  final int? voiceDurationSec;
  final String? giftEmoji;

  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    required this.content,
    required this.type,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.voiceDurationSec,
    this.giftEmoji,
  });

  @override
  List<Object?> get props => [
        id, conversationId, senderId, senderName, senderAvatarUrl,
        content, type, timestamp, status, voiceDurationSec, giftEmoji,
      ];
}
