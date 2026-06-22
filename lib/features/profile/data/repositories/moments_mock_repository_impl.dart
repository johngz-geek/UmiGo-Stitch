import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/moment_entity.dart';
import '../../domain/repositories/moments_repository.dart';

@LazySingleton(as: MomentsRepository)
class MomentsMockRepositoryImpl implements MomentsRepository {
  final List<MomentEntity> _moments = [
    MomentEntity(
      id: 'moment_1',
      imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=400',
      caption: 'Beautiful sunset in Cancun!',
      likes: 124,
      comments: 18,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    MomentEntity(
      id: 'moment_2',
      imageUrl: 'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=400',
      caption: 'Morning hike with friends.',
      likes: 89,
      comments: 7,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    MomentEntity(
      id: 'moment_3',
      imageUrl: 'https://images.unsplash.com/photo-1499346030926-9a72daac6e9b?w=400',
      caption: 'City lights at night.',
      likes: 256,
      comments: 32,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    MomentEntity(
      id: 'moment_4',
      imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=400',
      caption: 'Weekend getaway.',
      likes: 67,
      comments: 5,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    MomentEntity(
      id: 'moment_5',
      imageUrl: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400',
      caption: 'Nature is healing.',
      likes: 312,
      comments: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  @override
  Future<Either<Failure, List<MomentEntity>>> getMoments() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_moments));
  }
}
