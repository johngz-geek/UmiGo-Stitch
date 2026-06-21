// lib/features/auth/presentation/bloc/auth_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.phoneChanged(String phone) = _PhoneChanged;
  const factory AuthEvent.otpChanged(String otp) = _OtpChanged;
  const factory AuthEvent.sendOtpPressed() = _SendOtpPressed;
  const factory AuthEvent.verifyOtpPressed() = _VerifyOtpPressed;
  const factory AuthEvent.logoutPressed() = _LogoutPressed;
}
