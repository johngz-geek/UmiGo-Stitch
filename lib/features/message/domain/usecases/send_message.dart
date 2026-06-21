import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/message_repository.dart';

class SendMessageParams {
  final String conversationId;
  final String senderId;
  final String content;
  final MessageType type;

  const SendMessageParams({
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.type,
  });
}

@injectable
class SendMessageUseCase implements UseCase<MessageEntity, SendMessageParams> {
  final MessageRepository _repository;
  const SendMessageUseCase(this._repository);

  @override
  Future<Either<Failure, MessageEntity>> call(SendMessageParams params) {
    return _repository.sendMessage(
      conversationId: params.conversationId,
      senderId: params.senderId,
      content: params.content,
      type: params.type,
    );
  }
}
