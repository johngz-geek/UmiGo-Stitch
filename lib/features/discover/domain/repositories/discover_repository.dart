// lib/features/discover/domain/repositories/discover_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/room_entity.dart';

abstract class DiscoverRepository {
  Future<Either<Failure, List<RoomEntity>>> getNearbyRooms({
    required double lat,
    required double lng,
    double radiusMeters = 5000,
    String? category,
    int limit = 20,
  });

  Future<Either<Failure, VoiceMatchEntity>> startVoiceMatch({
    Map<String, dynamic>? preferences,
  });

  Future<Either<Failure, List<QuickChatEntity>>> getQuickChatMatches();

  Future<Either<Failure, void>> endVoiceMatch(String matchId);
}
