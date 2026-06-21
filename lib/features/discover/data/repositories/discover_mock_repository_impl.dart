// lib/features/discover/data/repositories/discover_mock_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/repositories/discover_repository.dart';

@Injectable(as: DiscoverRepository)
class DiscoverMockRepositoryImpl implements DiscoverRepository {
  @override
  Future<Either<Failure, List<RoomEntity>>> getNearbyRooms({
    required double lat,
    required double lng,
    double radiusMeters = 5000,
    String? category,
    int limit = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final mockRooms = [
      RoomEntity(
        id: 'room-1',
        ownerId: 'user-1',
        title: 'Noche de Karaoke',
        type: 'party',
        category: 'music',
        status: 'active',
        maxSeats: 8,
        isLocked: false,
        participantCount: 6,
        totalGifts: 124,
        lat: lat + 0.001,
        lng: lng + 0.001,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      RoomEntity(
        id: 'room-2',
        ownerId: 'user-2',
        title: 'Gaming Lounge',
        type: 'party',
        category: 'gaming',
        status: 'active',
        maxSeats: 8,
        isLocked: false,
        participantCount: 4,
        totalGifts: 56,
        lat: lat - 0.002,
        lng: lng + 0.003,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      RoomEntity(
        id: 'room-3',
        ownerId: 'user-3',
        title: 'Chat General Latino',
        type: 'party',
        category: 'chat',
        status: 'active',
        maxSeats: 8,
        isLocked: false,
        participantCount: 8,
        totalGifts: 230,
        lat: lat + 0.003,
        lng: lng - 0.001,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];

    return Right(mockRooms);
  }

  @override
  Future<Either<Failure, VoiceMatchEntity>> startVoiceMatch({
    Map<String, dynamic>? preferences,
  }) async {
    await Future.delayed(const Duration(seconds: 3));

    return Right(VoiceMatchEntity(
      matchId: 'match-${DateTime.now().millisecondsSinceEpoch}',
      peerId: 'peer-demo',
      peerName: 'María García',
      peerAvatarUrl: 'https://i.pravatar.cc/150?img=5',
      peerBio: 'Amante de la música y los videojuegos',
      matchDurationSeconds: 120,
      matchedAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, List<QuickChatEntity>>> getQuickChatMatches() async {
    await Future.delayed(const Duration(milliseconds: 600));

    return Right([
      QuickChatEntity(
        userId: 'qc-1',
        userName: 'Ana López',
        avatarUrl: 'https://i.pravatar.cc/150?img=9',
        lastMessage: 'Hola! ¿Cómo estás?',
        lastMessageAt: DateTime.now().subtract(const Duration(minutes: 2)),
        isOnline: true,
      ),
      QuickChatEntity(
        userId: 'qc-2',
        userName: 'Carlos Ruiz',
        avatarUrl: 'https://i.pravatar.cc/150?img=11',
        lastMessage: 'Jajaja sí, totalmente',
        lastMessageAt: DateTime.now().subtract(const Duration(minutes: 15)),
        isOnline: true,
      ),
      QuickChatEntity(
        userId: 'qc-3',
        userName: 'Sofia Martinez',
        avatarUrl: 'https://i.pravatar.cc/150?img=3',
        lastMessage: 'Nos vemos luego!',
        lastMessageAt: DateTime.now().subtract(const Duration(hours: 1)),
        isOnline: false,
      ),
    ]);
  }

  @override
  Future<Either<Failure, void>> endVoiceMatch(String matchId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const Right(null);
  }
}
