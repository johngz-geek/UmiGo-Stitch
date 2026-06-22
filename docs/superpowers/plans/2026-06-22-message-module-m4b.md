# M4b Message Enhanced Interactions Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add rich interaction types to private chat: voice messages, image sharing, gift sending with shop overlay, chat reactions, and a 1-on-1 voice call page.

**Architecture:** Extend existing `MessageEntity` / `MessageBloc` / `MessageEvent` to support reactions, voice call state, and new message types. Refactor `ChatBubble` into a type-dispatching widget. All new UI components follow the existing dark-theme + freezed + flutter_bloc patterns. No external plugins needed — image picker and voice recorder are simulated with mock data and timers.

**Tech Stack:** Flutter 3.22+, flutter_bloc, freezed, go_router, Material 3

## Global Constraints

- Flutter 3.22+ with Dart 3
- Use `withValues(alpha:)` — never `withOpacity()`
- Spanish UI copy throughout
- Dark mode only (`Color(0xFF0B0B0E)` background)
- Freezed private class names require `dynamic` parameter types in bloc handlers when referenced across files
- Mock repository pattern — no real camera, mic, or image-picker permissions
- Run `flutter pub run build_runner build --delete-conflicting-outputs` after any freezed change
- Run `flutter analyze` before every commit; 0 errors, 0 warnings required
- Frequent commits — one per task minimum

---

## File Structure

| File | Responsibility |
|------|---------------|
| `lib/features/message/domain/entities/message_entity.dart` | Extend with `reactions` field |
| `lib/features/message/presentation/bloc/message_event.dart` | Add `addReaction`, `startVoiceCall`, `endVoiceCall` |
| `lib/features/message/presentation/bloc/message_state.dart` | Add `isInVoiceCall`, `selectedMessageId` |
| `lib/features/message/presentation/bloc/message_bloc.dart` | Handle new events |
| `lib/features/message/presentation/widgets/chat_bubble.dart` | Refactor into type-dispatching widget |
| `lib/features/message/presentation/widgets/gift_bubble.dart` | Gift message visual (new) |
| `lib/features/message/presentation/widgets/voice_bubble.dart` | Voice message with play button + duration (new) |
| `lib/features/message/presentation/widgets/image_bubble.dart` | Image message with tap-to-expand (new) |
| `lib/features/message/presentation/widgets/gift_shop_panel.dart` | Bottom-sheet gift grid (new) |
| `lib/features/message/presentation/widgets/reaction_picker.dart` | Long-press emoji bar (new) |
| `lib/features/message/presentation/pages/private_chat_page.dart` | Wire gift panel, mic input, reactions |
| `lib/features/message/presentation/pages/one_on_one_voice_call_page.dart` | Full-screen voice call UI (new) |
| `lib/app.dart` | Add `/message/private-call` route |

---

### Task 1: Extend Domain & Bloc for M4b

**Files:**
- Modify: `lib/features/message/domain/entities/message_entity.dart`
- Modify: `lib/features/message/presentation/bloc/message_event.dart`
- Modify: `lib/features/message/presentation/bloc/message_state.dart`
- Modify: `lib/features/message/presentation/bloc/message_bloc.dart`
- Test: `flutter analyze` + `build_runner`

**Interfaces:**
- Consumes: Existing `MessageEntity`, `MessageEvent`, `MessageState`, `MessageBloc`
- Produces: `MessageEntity` with `reactions` field; `MessageEvent.addReaction`, `.startVoiceCall`, `.endVoiceCall`; `MessageState.isInVoiceCall`, `.selectedMessageId`

- [ ] **Step 1: Add `reactions` to `MessageEntity`**

Modify `lib/features/message/domain/entities/message_entity.dart`:

```dart
import 'package:equatable/equatable.dart';

enum MessageType { text, voice, image, gift, icebreaker }
enum MessageStatus { sending, sent, delivered, read, failed }

class MessageEntity extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;
  final int? voiceDurationSec;
  final String? giftEmoji;
  final List<String> reactions;

  const MessageEntity({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    required this.content,
    required this.type,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.voiceDurationSec,
    this.giftEmoji,
    this.reactions = const [],
  });

  MessageEntity copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    String? senderAvatarUrl,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    MessageStatus? status,
    int? voiceDurationSec,
    String? giftEmoji,
    List<String>? reactions,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      voiceDurationSec: voiceDurationSec ?? this.voiceDurationSec,
      giftEmoji: giftEmoji ?? this.giftEmoji,
      reactions: reactions ?? this.reactions,
    );
  }

  @override
  List<Object?> get props => [
        id, conversationId, senderId, senderName, senderAvatarUrl,
        content, type, timestamp, status, voiceDurationSec, giftEmoji, reactions,
      ];
}
```

- [ ] **Step 2: Add events to `message_event.dart`**

Modify `lib/features/message/presentation/bloc/message_event.dart`:

```dart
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
    int? voiceDurationSec,
    String? giftEmoji,
  }) = _SendMessage;

  const factory MessageEvent.selectConversation(String conversationId) =
      _SelectConversation;

  const factory MessageEvent.tabChanged(int index) = _TabChanged;

  const factory MessageEvent.addReaction({
    required String messageId,
    required String emoji,
  }) = _AddReaction;

  const factory MessageEvent.startVoiceCall(String conversationId) = _StartVoiceCall;

  const factory MessageEvent.endVoiceCall() = _EndVoiceCall;
}
```

- [ ] **Step 3: Add fields to `message_state.dart`**

Modify `lib/features/message/presentation/bloc/message_state.dart`:

```dart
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
```

- [ ] **Step 4: Add handlers to `message_bloc.dart`**

Modify `lib/features/message/presentation/bloc/message_bloc.dart`:

```dart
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
        final newReactions = [...msg.reactions, e.emoji];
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
```

- [ ] **Step 5: Run build_runner and analyze**

Run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
Expected: Succeeds with outputs for `message_event.freezed.dart`, `message_state.freezed.dart`.

Run:
```bash
flutter analyze lib/features/message/presentation/bloc/
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 6: Commit**

```bash
git add lib/features/message/domain/entities/message_entity.dart \
       lib/features/message/presentation/bloc/message_event.dart \
       lib/features/message/presentation/bloc/message_state.dart \
       lib/features/message/presentation/bloc/message_bloc.dart \
       lib/features/message/presentation/bloc/*.freezed.dart
git commit -m "feat(message): extend domain and bloc for M4b interactions"
```

---

### Task 2: Multi-Type Chat Bubble

**Files:**
- Modify: `lib/features/message/presentation/widgets/chat_bubble.dart`
- Create: `lib/features/message/presentation/widgets/gift_bubble.dart`
- Create: `lib/features/message/presentation/widgets/voice_bubble.dart`
- Create: `lib/features/message/presentation/widgets/image_bubble.dart`
- Test: `flutter analyze lib/features/message/presentation/widgets/`

**Interfaces:**
- Consumes: `MessageEntity` with `type`, `voiceDurationSec`, `giftEmoji`
- Produces: `ChatBubble` dispatches to `_TextBubble`, `_GiftBubble`, `_VoiceBubble`, `_ImageBubble`

- [ ] **Step 1: Create `gift_bubble.dart`**

Create `lib/features/message/presentation/widgets/gift_bubble.dart`:

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/message_entity.dart';

class GiftBubble extends StatelessWidget {
  final MessageEntity message;

  const GiftBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFFF97316)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message.giftEmoji ?? '🎁',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 8),
          Text(
            message.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Create `voice_bubble.dart`**

Create `lib/features/message/presentation/widgets/voice_bubble.dart`:

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/message_entity.dart';

class VoiceBubble extends StatefulWidget {
  final MessageEntity message;
  final bool isMe;

  const VoiceBubble({super.key, required this.message, required this.isMe});

  @override
  State<VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<VoiceBubble> {
  bool _isPlaying = false;

  String _formatDuration(int? seconds) {
    final s = seconds ?? 0;
    final m = s ~/ 60;
    final rem = s % 60;
    return '${m.toString().padLeft(2, '0')}:${rem.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: widget.isMe
            ? const Color(0xFF8B5CF6).withValues(alpha: 0.25)
            : const Color(0xFF2A2A35),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(widget.isMe ? 18 : 4),
          bottomRight: Radius.circular(widget.isMe ? 4 : 18),
        ),
        border: Border.all(
          color: widget.isMe
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.65,
        minWidth: 140,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() => _isPlaying = !_isPlaying),
            child: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 24,
              alignment: Alignment.centerLeft,
              child: Row(
                children: List.generate(12, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      height: 4 + (i % 5) * 4.0,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: _isPlaying ? 0.9 : 0.4,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(widget.message.voiceDurationSec),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Create `image_bubble.dart`**

Create `lib/features/message/presentation/widgets/image_bubble.dart`:

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/message_entity.dart';

class ImageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const ImageBubble({super.key, required this.message, required this.isMe});

  void _showFullScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, _, __) => Scaffold(
          backgroundColor: Colors.black.withValues(alpha: 0.95),
          body: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Center(
              child: Hero(
                tag: message.id,
                child: Image.network(
                  message.content,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return const CircularProgressIndicator(
                      color: Color(0xFF8B5CF6),
                    );
                  },
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 64,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => _showFullScreen(context),
        child: Hero(
          tag: message.id,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
              maxHeight: 240,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A35),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMe ? 18 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 18),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              message.content,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  height: 160,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF8B5CF6),
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 160,
                child: Center(
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Refactor `chat_bubble.dart`**

Replace entire content of `lib/features/message/presentation/widgets/chat_bubble.dart`:

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/message_entity.dart';
import 'gift_bubble.dart';
import 'image_bubble.dart';
import 'voice_bubble.dart';

class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;
  final VoidCallback? onLongPress;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.gift:
        return Align(
          alignment: Alignment.center,
          child: GiftBubble(message: message),
        );
      case MessageType.voice:
        return VoiceBubble(message: message, isMe: isMe);
      case MessageType.image:
        return ImageBubble(message: message, isMe: isMe);
      case MessageType.text:
      case MessageType.icebreaker:
        return _TextBubble(message: message, isMe: isMe);
    }
  }
}

class _TextBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const _TextBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.25)
              : const Color(0xFF2A2A35),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: Border.all(
            color: isMe
                ? const Color(0xFF8B5CF6).withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Text(
          message.content,
          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Run analyze**

```bash
flutter analyze lib/features/message/presentation/widgets/
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 6: Commit**

```bash
git add lib/features/message/presentation/widgets/chat_bubble.dart \
       lib/features/message/presentation/widgets/gift_bubble.dart \
       lib/features/message/presentation/widgets/voice_bubble.dart \
       lib/features/message/presentation/widgets/image_bubble.dart
git commit -m "feat(message): multi-type chat bubble for gift, voice, image"
```

---

### Task 3: Gift Shop Panel

**Files:**
- Create: `lib/features/message/presentation/widgets/gift_shop_panel.dart`
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart` (wire gift icon)
- Test: `flutter analyze` on both files

**Interfaces:**
- Consumes: `MessageBloc` via context; `sendMessage` with `MessageType.gift`
- Produces: `GiftShopPanel` widget shown via `showModalBottomSheet`

- [ ] **Step 1: Create `gift_shop_panel.dart`**

Create `lib/features/message/presentation/widgets/gift_shop_panel.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class _GiftItem {
  final String emoji;
  final String name;
  final int coins;

  const _GiftItem({required this.emoji, required this.name, required this.coins});
}

class GiftShopPanel extends StatelessWidget {
  final String conversationId;

  const GiftShopPanel({super.key, required this.conversationId});

  static const List<_GiftItem> _gifts = [
    _GiftItem(emoji: '🌹', name: 'Rosa', coins: 10),
    _GiftItem(emoji: '🧸', name: 'Osito', coins: 50),
    _GiftItem(emoji: '💎', name: 'Diamante', coins: 100),
    _GiftItem(emoji: '👑', name: 'Corona', coins: 200),
    _GiftItem(emoji: '🚀', name: 'Cohete', coins: 500),
    _GiftItem(emoji: '🔥', name: 'Fuego', coins: 20),
    _GiftItem(emoji: '🎸', name: 'Guitarra', coins: 80),
    _GiftItem(emoji: '🍫', name: 'Chocolate', coins: 30),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Text(
                    'Enviar regalo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.monetization_on, color: Color(0xFFF97316), size: 16),
                        SizedBox(width: 4),
                        Text(
                          '1,250',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 12,
                runSpacing: 16,
                children: _gifts.map((gift) {
                  return _GiftCard(
                    gift: gift,
                    onTap: () {
                      context.read<MessageBloc>().add(
                        MessageEvent.sendMessage(
                          conversationId: conversationId,
                          content: gift.name,
                          type: MessageType.gift,
                          giftEmoji: gift.emoji,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  final _GiftItem gift;
  final VoidCallback onTap;

  const _GiftCard({required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: (MediaQuery.of(context).size.width - 64) / 4,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(gift.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(
              gift.name,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monetization_on, color: const Color(0xFFF97316).withValues(alpha: 0.8), size: 12),
                const SizedBox(width: 2),
                Text(
                  '${gift.coins}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Wire gift icon in `private_chat_page.dart`**

In `lib/features/message/presentation/pages/private_chat_page.dart`, replace the gift `IconButton` (lines 133-135) with:

```dart
                  IconButton(
                    icon: const Icon(Icons.redeem, color: Color(0xFF8B5CF6)),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => GiftShopPanel(
                          conversationId: widget.conversation.id,
                        ),
                      );
                    },
                  ),
```

Add import at top of `private_chat_page.dart`:
```dart
import '../widgets/gift_shop_panel.dart';
```

- [ ] **Step 3: Run analyze**

```bash
flutter analyze lib/features/message/presentation/widgets/gift_shop_panel.dart lib/features/message/presentation/pages/private_chat_page.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 4: Commit**

```bash
git add lib/features/message/presentation/widgets/gift_shop_panel.dart \
       lib/features/message/presentation/pages/private_chat_page.dart
git commit -m "feat(message): gift shop panel and private chat wiring"
```

---

### Task 4: Voice Recorder Input

**Files:**
- Create: `lib/features/message/presentation/widgets/voice_recorder_button.dart`
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart`
- Test: `flutter analyze` on both files

**Interfaces:**
- Consumes: `MessageBloc` to dispatch `sendMessage` with `MessageType.voice`
- Produces: `VoiceRecorderButton` handles hold-to-record UX

- [ ] **Step 1: Create `voice_recorder_button.dart`**

Create `lib/features/message/presentation/widgets/voice_recorder_button.dart`:

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class VoiceRecorderButton extends StatefulWidget {
  final String conversationId;

  const VoiceRecorderButton({super.key, required this.conversationId});

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton> {
  bool _isRecording = false;
  int _durationSec = 0;
  Timer? _timer;
  Offset? _dragOffset;

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _durationSec = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _durationSec++);
    });
  }

  void _stopRecording({bool cancel = false}) {
    _timer?.cancel();
    _timer = null;
    final duration = _durationSec;
    setState(() {
      _isRecording = false;
      _durationSec = 0;
      _dragOffset = null;
    });
    if (!cancel && duration > 0) {
      context.read<MessageBloc>().add(
        MessageEvent.sendMessage(
          conversationId: widget.conversationId,
          content: 'Mensaje de voz',
          type: MessageType.voice,
          voiceDurationSec: duration,
        ),
      );
    }
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressEnd: (_) => _stopRecording(),
      onLongPressMoveUpdate: (details) {
        setState(() => _dragOffset = details.localOffset);
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_isRecording)
            Positioned(
              bottom: 60,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(_durationSec),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Desliza para cancelar',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _isRecording ? Colors.red.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isRecording ? Icons.mic : Icons.mic_none,
              color: _isRecording ? Colors.red : Colors.white.withValues(alpha: 0.5),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Replace bottom input in `private_chat_page.dart`**

Replace the bottom input Row (lines 109-149 in original) with:

```dart
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B0B0E),
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.sentiment_satisfied, color: Colors.white.withValues(alpha: 0.5)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(Icons.image, color: Colors.white.withValues(alpha: 0.5)),
                    onPressed: () => _showImagePicker(context),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.redeem, color: Color(0xFF8B5CF6)),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => GiftShopPanel(
                          conversationId: widget.conversation.id,
                        ),
                      );
                    },
                  ),
                  VoiceRecorderButton(conversationId: widget.conversation.id),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
```

Add `_showImagePicker` stub method to `_PrivateChatPageState` (will be implemented in Task 5):

```dart
  void _showImagePicker(BuildContext context) {
    // Implemented in Task 5
  }
```

Add import:
```dart
import '../widgets/voice_recorder_button.dart';
```

- [ ] **Step 3: Run analyze**

```bash
flutter analyze lib/features/message/presentation/widgets/voice_recorder_button.dart lib/features/message/presentation/pages/private_chat_page.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 4: Commit**

```bash
git add lib/features/message/presentation/widgets/voice_recorder_button.dart \
       lib/features/message/presentation/pages/private_chat_page.dart
git commit -m "feat(message): voice recorder input with hold-to-record UX"
```

---

### Task 5: Image Share & Fullscreen Viewer

**Files:**
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart`
- Test: `flutter analyze lib/features/message/presentation/pages/private_chat_page.dart`

**Interfaces:**
- Consumes: `MessageBloc` to dispatch `sendMessage` with `MessageType.image`
- Produces: `_showImagePicker` bottom sheet with mock image URLs

- [ ] **Step 1: Implement `_showImagePicker`**

Replace the `_showImagePicker` stub in `_PrivateChatPageState` with:

```dart
  void _showImagePicker(BuildContext context) {
    const mockImages = [
      'https://images.unsplash.com/photo-1516483638261-f4dbaf036963?w=400',
      'https://images.unsplash.com/photo-1523712999610-f77fbcfc3843?w=400',
      'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A24),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enviar imagen',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: mockImages.map((url) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      context.read<MessageBloc>().add(
                        MessageEvent.sendMessage(
                          conversationId: widget.conversation.id,
                          content: url,
                          type: MessageType.image,
                        ),
                      );
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      height: 100,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(url),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
```

- [ ] **Step 2: Run analyze**

```bash
flutter analyze lib/features/message/presentation/pages/private_chat_page.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 3: Commit**

```bash
git add lib/features/message/presentation/pages/private_chat_page.dart
git commit -m "feat(message): mock image picker and image message sending"
```

---

### Task 6: Chat Reaction System

**Files:**
- Create: `lib/features/message/presentation/widgets/reaction_picker.dart`
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart`
- Modify: `lib/features/message/presentation/widgets/chat_bubble.dart`
- Test: `flutter analyze` on modified files

**Interfaces:**
- Consumes: `MessageEvent.addReaction` via `MessageBloc`
- Produces: `ReactionPicker` overlay widget; reaction chips below bubbles

- [ ] **Step 1: Create `reaction_picker.dart`**

Create `lib/features/message/presentation/widgets/reaction_picker.dart`:

```dart
import 'package:flutter/material.dart';

class ReactionPicker extends StatelessWidget {
  final Function(String emoji) onSelected;

  const ReactionPicker({super.key, required this.onSelected});

  static const List<String> _emojis = ['❤️', '👍', '😂', '😮', '🔥', '👏'];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A35),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _emojis.map((emoji) {
            return GestureDetector(
              onTap: () {
                onSelected(emoji);
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Modify `chat_bubble.dart` to show reactions**

Replace the `ChatBubble` class (keep the other bubble classes) with:

```dart
class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;
  final VoidCallback? onLongPress;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          _buildContent(context),
          if (message.reactions.isNotEmpty)
            Container(
              margin: EdgeInsets.only(
                left: isMe ? 0 : 12,
                right: isMe ? 12 : 0,
                top: 2,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Wrap(
                spacing: 4,
                children: message.reactions.map((emoji) {
                  return Text(emoji, style: const TextStyle(fontSize: 14));
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.gift:
        return Align(
          alignment: Alignment.center,
          child: GiftBubble(message: message),
        );
      case MessageType.voice:
        return VoiceBubble(message: message, isMe: isMe);
      case MessageType.image:
        return ImageBubble(message: message, isMe: isMe);
      case MessageType.text:
      case MessageType.icebreaker:
        return _TextBubble(message: message, isMe: isMe);
    }
  }
}
```

- [ ] **Step 3: Wire long-press in `private_chat_page.dart`**

In the `ListView.builder` of `private_chat_page.dart`, replace the `ChatBubble` call with:

```dart
                    return ChatBubble(
                      message: msg,
                      isMe: msg.senderId == 'currentUser',
                      onLongPress: () {
                        showDialog(
                          context: context,
                          barrierColor: Colors.transparent,
                          builder: (ctx) => Stack(
                            children: [
                              Positioned(
                                bottom: MediaQuery.of(context).size.height * 0.4,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: ReactionPicker(
                                    onSelected: (emoji) {
                                      context.read<MessageBloc>().add(
                                        MessageEvent.addReaction(
                                          messageId: msg.id,
                                          emoji: emoji,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
```

Add import:
```dart
import '../widgets/reaction_picker.dart';
```

- [ ] **Step 4: Run analyze**

```bash
flutter analyze lib/features/message/presentation/widgets/reaction_picker.dart lib/features/message/presentation/widgets/chat_bubble.dart lib/features/message/presentation/pages/private_chat_page.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 5: Commit**

```bash
git add lib/features/message/presentation/widgets/reaction_picker.dart \
       lib/features/message/presentation/widgets/chat_bubble.dart \
       lib/features/message/presentation/pages/private_chat_page.dart
git commit -m "feat(message): chat reaction system with long-press picker"
```

---

### Task 7: 1-on-1 Voice Call Page

**Files:**
- Create: `lib/features/message/presentation/pages/one_on_one_voice_call_page.dart`
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart` (add call button)
- Modify: `lib/app.dart` (add route)
- Test: `flutter analyze` on new + modified files

**Interfaces:**
- Consumes: `ConversationEntity` via GoRouter extra; `MessageBloc` for `startVoiceCall`/`endVoiceCall`
- Produces: `OneOnOneVoiceCallPage` at route `/message/private-call`

- [ ] **Step 1: Create `one_on_one_voice_call_page.dart`**

Create `lib/features/message/presentation/pages/one_on_one_voice_call_page.dart`:

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/conversation_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class OneOnOneVoiceCallPage extends StatefulWidget {
  final ConversationEntity conversation;

  const OneOnOneVoiceCallPage({super.key, required this.conversation});

  @override
  State<OneOnOneVoiceCallPage> createState() => _OneOnOneVoiceCallPageState();
}

class _OneOnOneVoiceCallPageState extends State<OneOnOneVoiceCallPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _elapsedSec = 0;
  Timer? _timer;
  bool _isMuted = false;
  bool _isSpeaker = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSec++);
    });
    context.read<MessageBloc>().add(
      MessageEvent.startVoiceCall(widget.conversation.id),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _endCall() {
    context.read<MessageBloc>().add(const MessageEvent.endVoiceCall());
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      body: Stack(
        children: [
          // Ambient background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 0.8,
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 48),
                Text(
                  widget.conversation.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTime(_elapsedSec),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 180 + _pulseController.value * 20,
                      height: 180 + _pulseController.value * 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withValues(
                            alpha: 0.3 - _pulseController.value * 0.2,
                          ),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: CircleAvatar(
                          radius: 72,
                          backgroundColor: const Color(0xFF1A1A24),
                          backgroundImage: widget.conversation.avatarUrl != null
                              ? NetworkImage(widget.conversation.avatarUrl!)
                              : null,
                          child: widget.conversation.avatarUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 64,
                                  color: Colors.white.withValues(alpha: 0.4),
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallControlButton(
                        icon: _isMuted ? Icons.mic_off : Icons.mic,
                        label: _isMuted ? 'Silenciado' : 'Silenciar',
                        isActive: _isMuted,
                        onTap: () => setState(() => _isMuted = !_isMuted),
                      ),
                      _CallControlButton(
                        icon: Icons.call_end,
                        label: 'Colgar',
                        color: const Color(0xFFEF4444),
                        size: 64,
                        onTap: _endCall,
                      ),
                      _CallControlButton(
                        icon: _isSpeaker ? Icons.volume_up : Icons.volume_down,
                        label: 'Altavoz',
                        isActive: _isSpeaker,
                        onTap: () => setState(() => _isSpeaker = !_isSpeaker),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool isActive;
  final double size;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.isActive = false,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color ?? (isActive ? const Color(0xFF8B5CF6) : Colors.white.withValues(alpha: 0.1)),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Add call button to `private_chat_page.dart` app bar**

In the app bar `actions` list, add before the `more_vert` button:

```dart
                IconButton(
                  icon: const Icon(Icons.phone, color: Colors.white),
                  onPressed: () => context.push('/message/private-call', extra: widget.conversation),
                ),
```

- [ ] **Step 3: Add route to `app.dart`**

Add import:
```dart
import 'features/message/presentation/pages/one_on_one_voice_call_page.dart';
```

Add route after the `/message/official/event` route block:

```dart
      GoRoute(
        path: '/message/private-call',
        builder: (context, state) {
          final conv = state.extra as ConversationEntity;
          return OneOnOneVoiceCallPage(conversation: conv);
        },
      ),
```

- [ ] **Step 4: Run analyze**

```bash
flutter analyze lib/features/message/presentation/pages/one_on_one_voice_call_page.dart lib/features/message/presentation/pages/private_chat_page.dart lib/app.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 5: Commit**

```bash
git add lib/features/message/presentation/pages/one_on_one_voice_call_page.dart \
       lib/features/message/presentation/pages/private_chat_page.dart \
       lib/app.dart
git commit -m "feat(message): 1-on-1 voice call page with mute, speaker, hangup"
```

---

## Self-Review

**1. Spec coverage:**
| Requirement | Task |
|-------------|------|
| Gift message type + shop overlay | Task 1 (domain), Task 2 (GiftBubble), Task 3 (GiftShopPanel) |
| Voice message type + recorder | Task 1 (domain), Task 2 (VoiceBubble), Task 4 (VoiceRecorderButton) |
| Image message type + picker | Task 1 (domain), Task 2 (ImageBubble), Task 5 (image picker) |
| Chat reactions | Task 1 (domain), Task 6 (ReactionPicker + bubble rendering) |
| 1-on-1 voice call page | Task 1 (domain), Task 7 (OneOnOneVoiceCallPage) |

All 8 screens/widgets covered across 7 tasks.

**2. Placeholder scan:**
- No "TBD", "TODO", or vague descriptions found.
- Every code block is complete and copy-paste ready.
- All file paths are exact.

**3. Type consistency:**
- `MessageEvent.sendMessage` updated with optional `voiceDurationSec` and `giftEmoji` — used consistently in bloc, panel, and recorder.
- `MessageType` enum values match across all tasks (no renames).
- `MessageState.isInVoiceCall` and `selectedMessageId` used in Task 1 and Task 7.

**4. Build verification:**
- Task 1 explicitly includes `build_runner` step.
- Every task ends with `flutter analyze`.

---
