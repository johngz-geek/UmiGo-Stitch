import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/voice_match_history_entity.dart';
import '../../domain/repositories/voice_match_history_repository.dart';

@LazySingleton(as: VoiceMatchHistoryRepository)
class VoiceMatchHistoryMockRepositoryImpl implements VoiceMatchHistoryRepository {
  final List<VoiceMatchHistoryEntity> _history = [
    VoiceMatchHistoryEntity(
      id: 'vmh_1',
      userName: 'MariaStar',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      durationSeconds: 420,
      calledAt: DateTime.now().subtract(const Duration(hours: 1)),
      isOutgoing: true,
    ),
    VoiceMatchHistoryEntity(
      id: 'vmh_2',
      userName: 'CarlosG',
      avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
      durationSeconds: 180,
      calledAt: DateTime.now().subtract(const Duration(hours: 3)),
      isOutgoing: false,
    ),
    VoiceMatchHistoryEntity(
      id: 'vmh_3',
      userName: 'AnaT',
      avatarUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      durationSeconds: 600,
      calledAt: DateTime.now().subtract(const Duration(days: 1)),
      isOutgoing: true,
    ),
    VoiceMatchHistoryEntity(
      id: 'vmh_4',
      userName: 'LuisM',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      durationSeconds: 90,
      calledAt: DateTime.now().subtract(const Duration(days: 2)),
      isOutgoing: false,
    ),
    VoiceMatchHistoryEntity(
      id: 'vmh_5',
      userName: 'SofiaG',
      avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      durationSeconds: 300,
      calledAt: DateTime.now().subtract(const Duration(days: 3)),
      isOutgoing: true,
    ),
  ];

  @override
  Future<Either<Failure, List<VoiceMatchHistoryEntity>>> getVoiceMatchHistory() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_history));
  }
}
