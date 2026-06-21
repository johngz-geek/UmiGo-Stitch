// lib/features/auth/presentation/bloc/auth_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default('') String phone,
    @Default('') String otp,
    @Default(false) bool isLoading,
    @Default(false) bool isOtpSent,
    @Default(false) bool isAuthenticated,
    UserEntity? user,
    @Default('') String errorMessage,
    @Default(60) int resendSeconds,
  }) = _AuthState;
}
