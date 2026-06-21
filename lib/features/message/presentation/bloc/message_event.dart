// lib/features/message/presentation/bloc/message_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/message_entity.dart';

part 'message_event.freezed.dart';

@freezed
class MessageEvent with _$MessageEvent {
  const factory MessageEvent.loadConversations() = _LoadConversations;

  const factory MessageEvent.loadMessages(String conversationId) = _LoadMessages;

  const factory MessageEvent.sendMessage({
    required String conversationId,
    required String content,
    required MessageType type,
  }) = _SendMessage;

  const factory MessageEvent.selectConversation(String conversationId) =
      _SelectConversation;

  const factory MessageEvent.tabChanged(int index) = _TabChanged;
}
