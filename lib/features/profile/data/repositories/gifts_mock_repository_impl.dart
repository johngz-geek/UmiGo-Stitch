import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/gift_entity.dart';
import '../../domain/repositories/gifts_repository.dart';

@LazySingleton(as: GiftsRepository)
class GiftsMockRepositoryImpl implements GiftsRepository {
  final List<GiftEntity> _gifts = [
    GiftEntity(
      id: 'gift_1',
      name: 'Golden Rose',
      imageUrl: 'https://images.unsplash.com/photo-1518621736915-f3b1c41bfd00?w=400',
      senderName: 'Maria Lopez',
      senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      receivedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    GiftEntity(
      id: 'gift_2',
      name: 'Crystal Heart',
      imageUrl: 'https://images.unsplash.com/photo-1518199266791-5375a83190b7?w=400',
      senderName: 'Carlos Ruiz',
      senderAvatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
      receivedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    GiftEntity(
      id: 'gift_3',
      name: 'Star Dust',
      imageUrl: 'https://images.unsplash.com/photo-1465101162946-4377e57745c3?w=400',
      senderName: 'Ana Torres',
      senderAvatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      receivedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    GiftEntity(
      id: 'gift_4',
      name: 'Magic Wand',
      imageUrl: 'https://images.unsplash.com/photo-1513542789411-b6a5d4f31634?w=400',
      senderName: 'Luis Mendez',
      senderAvatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
      receivedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    GiftEntity(
      id: 'gift_5',
      name: 'Rainbow Gem',
      imageUrl: 'https://images.unsplash.com/photo-1504198458649-3128b932f49e?w=400',
      senderName: 'Sofia Garcia',
      senderAvatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      receivedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  @override
  Future<Either<Failure, List<GiftEntity>>> getGifts() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_gifts));
  }
}
