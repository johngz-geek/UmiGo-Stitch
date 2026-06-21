// lib/features/message/presentation/bloc/message_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';

part 'message_state.freezed.dart';

enum MessageTab { all, friends, official }

@freezed
class MessageState with _$MessageState {
  const factory MessageState({
    @Default(false) bool isLoading,
    @Default([]) List<ConversationEntity> conversations,
    @Default([]) List<MessageEntity> messages,
    String? currentConversationId,
    @Default('') String errorMessage,
    @Default(MessageTab.all) MessageTab activeTab,
    @Default(0) int totalUnreadCount,
    @Default(false) bool isInVoiceCall,
    String? selectedMessageId,
  }) = _MessageState;
}
