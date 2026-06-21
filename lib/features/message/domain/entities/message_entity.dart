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
  final List<String> reactions;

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
    this.reactions = const [],
  });

  MessageEntity copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? senderAvatarUrl,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    MessageStatus? status,
    int? voiceDurationSec,
    String? giftEmoji,
    List<String>? reactions,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      voiceDurationSec: voiceDurationSec ?? this.voiceDurationSec,
      giftEmoji: giftEmoji ?? this.giftEmoji,
      reactions: reactions ?? this.reactions,
    );
  }

  @override
  List<Object?> get props => [
        id, conversationId, senderId, senderName, senderAvatarUrl,
        content, type, timestamp, status, voiceDurationSec, giftEmoji, reactions,
      ];
}
