// lib/features/auth/domain/usecases/send_otp.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SendOtpUseCase implements UseCase<void, SendOtpParams> {
  final AuthRepository repository;

  const SendOtpUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SendOtpParams params) {
    return repository.sendOtp(phone: params.phone, countryCode: params.countryCode);
  }
}

class SendOtpParams extends Equatable {
  final String phone;
  final String countryCode;

  const SendOtpParams({required this.phone, required this.countryCode});

  @override
  List<Object?> get props => [phone, countryCode];
}
