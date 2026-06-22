import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/hall_of_fame_entity.dart';
import '../../domain/repositories/hall_of_fame_repository.dart';

@LazySingleton(as: HallOfFameRepository)
class HallOfFameMockRepositoryImpl implements HallOfFameRepository {
  final List<HallOfFameEntity> _hallOfFame = const [
    HallOfFameEntity(
      id: 'hof_1',
      rank: 1,
      userName: 'ElRey2024',
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
      score: 98500,
      level: 42,
    ),
    HallOfFameEntity(
      id: 'hof_2',
      rank: 2,
      userName: 'MariaStar',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      score: 87200,
      level: 39,
    ),
    HallOfFameEntity(
      id: 'hof_3',
      rank: 3,
      userName: 'CarlosG',
      avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
      score: 84500,
      level: 38,
    ),
    HallOfFameEntity(
      id: 'hof_4',
      rank: 4,
      userName: 'AnaT',
      avatarUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      score: 76100,
      level: 35,
    ),
    HallOfFameEntity(
      id: 'hof_5',
      rank: 5,
      userName: 'LuisM',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      score: 65400,
      level: 33,
    ),
    HallOfFameEntity(
      id: 'hof_6',
      rank: 6,
      userName: 'SofiaG',
      avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      score: 59800,
      level: 30,
    ),
    HallOfFameEntity(
      id: 'hof_7',
      rank: 7,
      userName: 'DiegoR',
      avatarUrl: 'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=400',
      score: 54200,
      level: 28,
    ),
    HallOfFameEntity(
      id: 'hof_8',
      rank: 8,
      userName: 'LuciaV',
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      score: 48900,
      level: 26,
    ),
  ];

  @override
  Future<Either<Failure, List<HallOfFameEntity>>> getHallOfFame() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_hallOfFame));
  }
}
