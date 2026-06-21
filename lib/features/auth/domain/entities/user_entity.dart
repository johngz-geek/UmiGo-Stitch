// lib/features/auth/domain/entities/user_entity.dart
import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String? phone;
  final String? email;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final String? gender;
  final DateTime? birthDate;
  final String? countryCode;
  final String? language;
  final DateTime? lastOnlineAt;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    this.phone,
    this.email,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.gender,
    this.birthDate,
    this.countryCode,
    this.language,
    this.lastOnlineAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, phone, email, username];
}
