import 'package:equatable/equatable.dart';

class MomentEntity extends Equatable {
  final String id;
  final String imageUrl;
  final String caption;
  final int likes;
  final int comments;
  final DateTime createdAt;

  const MomentEntity({
    required this.id,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        imageUrl,
        caption,
        likes,
        comments,
        createdAt,
      ];
}
