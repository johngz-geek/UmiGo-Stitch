import 'package:equatable/equatable.dart';

enum ConversationType { private, official, family, global }

class ConversationEntity extends Equatable {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final ConversationType type;
  final bool isVoiceMessage;
  final int? voiceDurationSec;

  const ConversationEntity({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
    required this.type,
    this.isVoiceMessage = false,
    this.voiceDurationSec,
  });

  @override
  List<Object?> get props => [
        id, name, avatarUrl, lastMessage, lastMessageTime,
        unreadCount, isOnline, type, isVoiceMessage, voiceDurationSec,
      ];
}
