import 'package:equatable/equatable.dart';

class GiftEntity extends Equatable {
  final String id;
  final String name;
  final String imageUrl;
  final String senderName;
  final String senderAvatar;
  final DateTime receivedAt;

  const GiftEntity({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.senderName,
    required this.senderAvatar,
    required this.receivedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        senderName,
        senderAvatar,
        receivedAt,
      ];
}
