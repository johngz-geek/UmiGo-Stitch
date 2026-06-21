// lib/features/auth/data/repositories/auth_mock_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

@Injectable(as: AuthRepository)
class AuthMockRepositoryImpl implements AuthRepository {
  String? _currentPhone;
  String? _mockToken;

  @override
  Future<Either<Failure, void>> sendOtp({
    required String phone,
    required String countryCode,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentPhone = phone;
    return const Right(null);
  }

  @override
  Future<Either<Failure, AuthResult>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    if (otp != '123456') {
      return const Left(ServerFailure(message: 'Invalid OTP'));
    }

    final user = UserEntity(
      id: 'mock-user-id',
      phone: phone,
      username: 'usuario_demo',
      displayName: 'Usuario Demo',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      countryCode: 'MX',
      language: 'es',
      createdAt: DateTime.now(),
    );

    _mockToken = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';

    return Right(AuthResult(
      accessToken: _mockToken!,
      refreshToken: 'mock_refresh_token',
      expiresIn: 3600,
      user: user,
    ));
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    if (_mockToken == null) return const Right(null);
    return Right(UserEntity(
      id: 'mock-user-id',
      phone: _currentPhone,
      username: 'usuario_demo',
      displayName: 'Usuario Demo',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      countryCode: 'MX',
      language: 'es',
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, void>> logout() async {
    _mockToken = null;
    _currentPhone = null;
    return const Right(null);
  }
}
