import 'package:equatable/equatable.dart';

class VisitorEntity extends Equatable {
  final String id;
  final String userName;
  final String avatarUrl;
  final DateTime visitedAt;
  final bool isNew;

  const VisitorEntity({
    required this.id,
    required this.userName,
    required this.avatarUrl,
    required this.visitedAt,
    this.isNew = false,
  });

  @override
  List<Object?> get props => [
        id,
        userName,
        avatarUrl,
        visitedAt,
        isNew,
      ];
}
