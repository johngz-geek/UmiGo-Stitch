import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';

@Injectable(as: ProfileRepository)
class ProfileMockRepositoryImpl implements ProfileRepository {
  ProfileEntity _profile = const ProfileEntity(
    id: 'u_102938',
    username: 'MatiasGomez',
    displayName: 'Matias Gomez',
    avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
    bio: 'Amante de la música y los viajes 🎸✈️',
    gender: 'male',
    birthDate: null,
    location: 'CDMX, MX',
    isOnline: true,
    followers: 1240,
    following: 356,
    likes: 8920,
    charmLevel: 12,
    battleLevel: 8,
    charmXp: 2450,
    battleXp: 1800,
    coins: 1250,
    diamonds: 340,
  );

  @override
  Future<Either<Failure, ProfileEntity>> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_profile);
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile(
    ProfileEntity profile,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _profile = profile;
    return Right(_profile);
  }
}
