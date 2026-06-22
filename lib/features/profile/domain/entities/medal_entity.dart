import 'package:equatable/equatable.dart';

class MedalEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String iconUrl;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const MedalEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        iconUrl,
        isUnlocked,
        unlockedAt,
      ];
}
