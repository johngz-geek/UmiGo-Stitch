import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/message_repository.dart';

@Injectable(as: MessageRepository)
class MessageMockRepositoryImpl implements MessageRepository {
  final List<ConversationEntity> _conversations = [
    const ConversationEntity(
      id: 'conv_1',
      name: 'Mateo Garcia',
      lastMessage: 'Nos vemos en la plaza?',
      lastMessageTime: null,
      unreadCount: 2,
      isOnline: true,
      type: ConversationType.private,
    ),
    const ConversationEntity(
      id: 'conv_2',
      name: 'Sofia Lopez',
      lastMessage: 'What\'s up!',
      lastMessageTime: null,
      unreadCount: 0,
      isOnline: false,
      type: ConversationType.private,
    ),
    const ConversationEntity(
      id: 'conv_3',
      name: 'UmiGo Official',
      lastMessage: 'Nuevo evento este finde',
      lastMessageTime: null,
      unreadCount: 1,
      isOnline: false,
      type: ConversationType.official,
    ),
    const ConversationEntity(
      id: 'conv_family',
      name: 'Los Lobos',
      lastMessage: 'Mom: Cena hoy?',
      lastMessageTime: null,
      unreadCount: 0,
      isOnline: true,
      type: ConversationType.family,
    ),
  ];

  final Map<String, List<MessageEntity>> _messages = {
    'conv_1': [
      MessageEntity(
        id: 'm1',
        conversationId: 'conv_1',
        senderId: 'user_1',
        senderName: 'Mateo Garcia',
        content: 'Hey! Que tal?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      MessageEntity(
        id: 'm2',
        conversationId: 'conv_1',
        senderId: 'me',
        senderName: 'Yo',
        content: 'Todo bien, tu?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
    ],
    'global': [
      MessageEntity(
        id: 'gm1',
        conversationId: 'global',
        senderId: 'user_ana',
        senderName: 'Ana Perez',
        content: 'Alguien quiere jugar?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
      MessageEntity(
        id: 'gm2',
        conversationId: 'global',
        senderId: 'user_luis',
        senderName: 'Luis Torres',
        content: 'Yo me apunto en 10 min',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      MessageEntity(
        id: 'gm3',
        conversationId: 'global',
        senderId: 'user_sofia',
        senderName: 'Sofia Lopez',
        content: 'Hay evento nuevo este finde?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 6)),
      ),
      MessageEntity(
        id: 'gm4',
        conversationId: 'global',
        senderId: 'user_marco',
        senderName: 'Marco Diaz',
        content: 'Si! En el centro comercial',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
    ],
    'family': [
      MessageEntity(
        id: 'fm1',
        conversationId: 'family',
        senderId: 'mama',
        senderName: 'Mama',
        content: 'Cena hoy?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      MessageEntity(
        id: 'fm2',
        conversationId: 'family',
        senderId: 'papa',
        senderName: 'Papa',
        content: 'Si, a las 8',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      MessageEntity(
        id: 'fm3',
        conversationId: 'family',
        senderId: 'luis',
        senderName: 'Luis',
        content: 'Yo llego tarde, sin mi',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      MessageEntity(
        id: 'fm4',
        conversationId: 'family',
        senderId: 'ana',
        senderName: 'Ana',
        content: 'Traigan postre!',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
    ],
  };

  @override
  Future<Either<Failure, List<ConversationEntity>>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Right(_conversations);
  }

  @override
  Future<Either<Failure, List<MessageEntity>>> getMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return Right(_messages[conversationId] ?? []);
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    required MessageType type,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final message = MessageEntity(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: senderId,
      senderName: 'Yo',
      content: content,
      type: type,
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
    );
    _messages.putIfAbsent(conversationId, () => []).add(message);
    return Right(message);
  }
}
