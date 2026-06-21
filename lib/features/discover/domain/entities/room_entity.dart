// lib/features/discover/domain/entities/room_entity.dart
import 'package:equatable/equatable.dart';

class RoomEntity extends Equatable {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String type; // party, pk, private
  final String? category; // gaming, chat, music
  final String status; // active, closed, suspended
  final int maxSeats;
  final bool isLocked;
  final String? backgroundUrl;
  final String? language;
  final String? countryCode;
  final double? lat;
  final double? lng;
  final int participantCount;
  final int totalGifts;
  final DateTime createdAt;

  const RoomEntity({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    required this.type,
    this.category,
    required this.status,
    required this.maxSeats,
    required this.isLocked,
    this.backgroundUrl,
    this.language,
    this.countryCode,
    this.lat,
    this.lng,
    required this.participantCount,
    required this.totalGifts,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, ownerId, title, type];
}

class VoiceMatchEntity extends Equatable {
  final String matchId;
  final String peerId;
  final String peerName;
  final String? peerAvatarUrl;
  final String? peerBio;
  final int matchDurationSeconds;
  final DateTime matchedAt;

  const VoiceMatchEntity({
    required this.matchId,
    required this.peerId,
    required this.peerName,
    this.peerAvatarUrl,
    this.peerBio,
    required this.matchDurationSeconds,
    required this.matchedAt,
  });

  @override
  List<Object?> get props => [matchId, peerId];
}

class QuickChatEntity extends Equatable {
  final String userId;
  final String userName;
  final String? avatarUrl;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool isOnline;

  const QuickChatEntity({
    required this.userId,
    required this.userName,
    this.avatarUrl,
    this.lastMessage,
    this.lastMessageAt,
    required this.isOnline,
  });

  @override
  List<Object?> get props => [userId];
}
