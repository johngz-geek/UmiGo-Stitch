import 'package:equatable/equatable.dart';

class HallOfFameEntity extends Equatable {
  final String id;
  final int rank;
  final String userName;
  final String avatarUrl;
  final int score;
  final int level;

  const HallOfFameEntity({
    required this.id,
    required this.rank,
    required this.userName,
    required this.avatarUrl,
    required this.score,
    required this.level,
  });

  @override
  List<Object?> get props => [
        id,
        rank,
        userName,
        avatarUrl,
        score,
        level,
      ];
}
