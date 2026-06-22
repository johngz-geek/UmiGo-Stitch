import 'package:equatable/equatable.dart';

class VoiceMatchHistoryEntity extends Equatable {
  final String id;
  final String userName;
  final String avatarUrl;
  final int durationSeconds;
  final DateTime calledAt;
  final bool isOutgoing;

  const VoiceMatchHistoryEntity({
    required this.id,
    required this.userName,
    required this.avatarUrl,
    required this.durationSeconds,
    required this.calledAt,
    required this.isOutgoing,
  });

  @override
  List<Object?> get props => [
        id,
        userName,
        avatarUrl,
        durationSeconds,
        calledAt,
        isOutgoing,
      ];
}
