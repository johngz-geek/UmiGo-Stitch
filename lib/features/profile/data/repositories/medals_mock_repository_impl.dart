import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/medal_entity.dart';
import '../../domain/repositories/medals_repository.dart';

@LazySingleton(as: MedalsRepository)
class MedalsMockRepositoryImpl implements MedalsRepository {
  final List<MedalEntity> _medals = [
    const MedalEntity(
      id: 'medal_1',
      name: 'First Steps',
      description: 'Complete your profile setup.',
      iconUrl: 'https://images.unsplash.com/photo-1567427017947-545c5f8d16ad?w=400',
      isUnlocked: true,
      unlockedAt: null,
    ),
    const MedalEntity(
      id: 'medal_2',
      name: 'Social Butterfly',
      description: 'Make 10 friends on UmiGo.',
      iconUrl: 'https://images.unsplash.com/photo-1511632765486-a01980e01a18?w=400',
      isUnlocked: true,
      unlockedAt: null,
    ),
    const MedalEntity(
      id: 'medal_3',
      name: 'Voice Master',
      description: 'Spend 10 hours in voice rooms.',
      iconUrl: 'https://images.unsplash.com/photo-1516280440614-6697288d5d38?w=400',
      isUnlocked: false,
      unlockedAt: null,
    ),
    const MedalEntity(
      id: 'medal_4',
      name: 'Generous Giver',
      description: 'Send 50 gifts to other users.',
      iconUrl: 'https://images.unsplash.com/photo-1512909006721-3d6018887383?w=400',
      isUnlocked: false,
      unlockedAt: null,
    ),
    const MedalEntity(
      id: 'medal_5',
      name: 'Top Contributor',
      description: 'Post 20 moments.',
      iconUrl: 'https://images.unsplash.com/photo-1493612276216-ee3925520721?w=400',
      isUnlocked: true,
      unlockedAt: null,
    ),
    const MedalEntity(
      id: 'medal_6',
      name: 'Legendary',
      description: 'Reach level 50.',
      iconUrl: 'https://images.unsplash.com/photo-1535581652167-3d6693c03179?w=400',
      isUnlocked: false,
      unlockedAt: null,
    ),
  ];

  @override
  Future<Either<Failure, List<MedalEntity>>> getMedals() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_medals));
  }
}
