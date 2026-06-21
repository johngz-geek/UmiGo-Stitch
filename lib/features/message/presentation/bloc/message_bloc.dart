// lib/features/message/presentation/bloc/message_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/get_messages.dart';
import '../../domain/usecases/send_message.dart';
import 'message_event.dart';
import 'message_state.dart';

@injectable
class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final GetConversationsUseCase _getConversations;
  final GetMessagesUseCase _getMessages;
  final SendMessageUseCase _sendMessage;

  MessageBloc({
    required GetConversationsUseCase getConversations,
    required GetMessagesUseCase getMessages,
    required SendMessageUseCase sendMessage,
  })  : _getConversations = getConversations,
        _getMessages = getMessages,
        _sendMessage = sendMessage,
        super(const MessageState()) {
    on<MessageEvent>(_onEvent);
  }

  Future<void> _onEvent(MessageEvent event, Emitter<MessageState> emit) async {
    await event.map(
      loadConversations: (_) async => _onLoadConversations(emit),
      loadMessages: (e) async => _onLoadMessages(e.conversationId, emit),
      sendMessage: (e) async => _onSendMessage(e, emit),
      selectConversation: (e) async => _onSelectConversation(e.conversationId, emit),
      tabChanged: (e) async => _onTabChanged(e.index, emit),
      addReaction: (e) async => _onAddReaction(e, emit),
      startVoiceCall: (e) async => _onStartVoiceCall(e.conversationId, emit),
      endVoiceCall: (_) async => _onEndVoiceCall(emit),
    );
  }

  Future<void> _onLoadConversations(Emitter<MessageState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _getConversations(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (conversations) {
        final totalUnread = conversations.fold<int>(
          0,
          (sum, c) => sum + c.unreadCount,
        );
        emit(state.copyWith(
          isLoading: false,
          conversations: conversations,
          totalUnreadCount: totalUnread,
        ));
      },
    );
  }

  Future<void> _onLoadMessages(
    String conversationId,
    Emitter<MessageState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: '',
      currentConversationId: conversationId,
    ));
    final result = await _getMessages(GetMessagesParams(conversationId));
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (messages) => emit(state.copyWith(
        isLoading: false,
        messages: messages,
      )),
    );
  }

  Future<void> _onSendMessage(
    dynamic event,
    Emitter<MessageState> emit,
  ) async {
    final optimisticMessage = MessageEntity(
      id: 'temp-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: event.conversationId,
      senderId: 'currentUser',
      senderName: 'Current User',
      content: event.content,
      type: event.type,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      voiceDurationSec: event.voiceDurationSec,
      giftEmoji: event.giftEmoji,
    );

    emit(state.copyWith(
      messages: [...state.messages, optimisticMessage],
      errorMessage: '',
    ));

    final result = await _sendMessage(SendMessageParams(
      conversationId: event.conversationId,
      senderId: 'currentUser',
      content: event.content,
      type: event.type,
    ));

    result.fold(
      (failure) {
        final updatedMessages = state.messages.map((msg) {
          if (msg.id == optimisticMessage.id) {
            return msg.copyWith(status: MessageStatus.failed);
          }
          return msg;
        }).toList();
        emit(state.copyWith(
          messages: updatedMessages,
          errorMessage: failure.message,
        ));
      },
      (sentMessage) {
        final updatedMessages = state.messages.map((msg) {
          if (msg.id == optimisticMessage.id) {
            return sentMessage;
          }
          return msg;
        }).toList();
        emit(state.copyWith(messages: updatedMessages));
      },
    );
  }

  void _onSelectConversation(
    String conversationId,
    Emitter<MessageState> emit,
  ) {
    emit(state.copyWith(currentConversationId: conversationId));
  }

  void _onTabChanged(int index, Emitter<MessageState> emit) {
    final tab = MessageTab.values[index];
    emit(state.copyWith(activeTab: tab));
  }

  void _onAddReaction(dynamic e, Emitter<MessageState> emit) {
    final updatedMessages = state.messages.map((msg) {
      if (msg.id == e.messageId) {
        final newReactions = List<String>.from(msg.reactions)..add(e.emoji as String);
        return msg.copyWith(reactions: newReactions);
      }
      return msg;
    }).toList();
    emit(state.copyWith(messages: updatedMessages, selectedMessageId: null));
  }

  void _onStartVoiceCall(String conversationId, Emitter<MessageState> emit) {
    emit(state.copyWith(isInVoiceCall: true, currentConversationId: conversationId));
  }

  void _onEndVoiceCall(Emitter<MessageState> emit) {
    emit(state.copyWith(isInVoiceCall: false));
  }
}
