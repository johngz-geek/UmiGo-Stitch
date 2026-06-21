# Message Module (M4a) Design Spec

> **Date:** 2026-06-22
> **Scope:** M4a — Core Message module (9 screens + architecture)
> **Next:** M4b — Enhanced private chat interactions (voice call, gifts, icebreakers)

---

## Goal

Build the core Message tab experience: conversation list with category tabs, private chat, global chat, family chat with voice lounge, and official messages. This establishes the messaging architecture that M4b enhancements will plug into.

---

## Architecture

Clean Architecture with Presentation / Domain / Data layers, consistent with Discover module (M3).

- **State Management:** `flutter_bloc` + `freezed` (immutable states, `event.map()` pattern)
- **Navigation:** `go_router`, all routes registered in `app.dart`
- **DI:** `get_it` + `injectable` (code generation)
- **UI-first:** Mock repository pattern for all data

### File Structure

```
lib/features/message/
├── presentation/
│   ├── bloc/
│   │   ├── message_bloc.dart
│   │   ├── message_event.dart
│   │   └── message_state.dart
│   ├── pages/
│   │   ├── message_main_page.dart
│   │   ├── global_chat_page.dart
│   │   ├── family_chat_page.dart
│   │   ├── family_voice_lounge_page.dart
│   │   ├── official_messages_page.dart
│   │   ├── official_event_detail_page.dart
│   │   ├── private_chat_page.dart
│   │   └── private_chat_first_contact_page.dart
│   └── widgets/
│       ├── conversation_list_item.dart
│       ├── chat_bubble.dart
│       ├── voice_message_bar.dart
│       └── global_chat_card.dart
├── domain/
│   ├── entities/
│   │   ├── conversation_entity.dart
│   │   └── message_entity.dart
│   ├── repositories/
│   │   └── message_repository.dart
│   └── usecases/
│       ├── get_conversations.dart
│       ├── get_messages.dart
│       └── send_message.dart
└── data/
    └── repositories/
        └── message_mock_repository_impl.dart
```

---

## Global Constraints

- **Brand colors:** Primary `#8B5CF6`, Secondary `#F97316`, Background `#0B0B0E`
- **Theme:** Dark mode only, Material 3
- **Opacity API:** `withValues(alpha:)` replaces deprecated `withOpacity`
- **Freezed private classes:** Use `dynamic` parameter types in bloc handlers when freezed private classes are not accessible across files
- **UI copy:** Spanish user-facing text
- **Routing:** All routes registered in `lib/app.dart`
- **Shell integration:** `MessageMainPage` replaces `TabPlaceholder` at `/message` route; `ShellBloc.unreadMessageCount` syncs from `MessageBloc`

---

## Entities

### ConversationEntity

| Field | Type | Notes |
|-------|------|-------|
| id | String | Unique conversation ID |
| name | String | Display name |
| avatarUrl | String? | Avatar image URL |
| lastMessage | String? | Preview of last message |
| lastMessageTime | DateTime? | Timestamp of last activity |
| unreadCount | int | Unread badge count |
| isOnline | bool | Green dot indicator |
| type | ConversationType | `private`, `official`, `family`, `global` |
| isVoiceMessage | bool | Last message is voice |
| voiceDurationSec | int? | Voice message duration |

### MessageEntity

| Field | Type | Notes |
|-------|------|-------|
| id | String | Unique message ID |
| conversationId | String | Parent conversation |
| senderId | String | Sender user ID |
| senderName | String | Sender display name |
| senderAvatarUrl | String? | Sender avatar |
| content | String | Message text / description |
| type | MessageType | `text`, `voice`, `image`, `gift`, `icebreaker` |
| timestamp | DateTime | Message time |
| status | MessageStatus | `sending`, `sent`, `delivered`, `read` |
| voiceDurationSec | int? | For voice messages |
| giftEmoji | String? | For gift messages |

### Enums

```dart
enum ConversationType { private, official, family, global }
enum MessageType { text, voice, image, gift, icebreaker }
enum MessageStatus { sending, sent, delivered, read }
```

---

## Data Flow

1. **MessageMainPage init** → dispatches `loadConversations` → MockRepo returns categorized list
2. **Tab switch** (All / Friends / Official) → Bloc filters `conversations` by `type`, no network call
3. **Tap conversation** → routes to `/message/chat` with `ConversationEntity` as `extra`
4. **PrivateChatPage init** → dispatches `loadMessages(conversationId)` → loads messages for that conversation
5. **Send message** → dispatches `sendMessage` → optimistic UI (status = `sending`, then `sent`)
6. **Unread sync** → `MessageBloc` computes total unread from `conversations`; `ShellBloc` reads this to update bottom nav badge

---

## Routes

| Path | Page | Notes |
|------|------|-------|
| `/message` | `MessageMainPage` | Inside ShellRoute, replaces `TabPlaceholder` |
| `/message/chat` | `PrivateChatPage` | `extra`: `ConversationEntity` |
| `/message/global-chat` | `GlobalChatPage` | |
| `/message/family-chat` | `FamilyChatPage` | |
| `/message/family-voice` | `FamilyVoiceLoungePage` | |
| `/message/official` | `OfficialMessagesPage` | |
| `/message/official/event` | `OfficialEventDetailPage` | |
| `/message/first-contact` | `PrivateChatFirstContactPage` | |

---

## Screens

### 1. Message Main Page

- Header: "Mensajes" title + search icon + more icon
- Top cards: Global Chat (purple gradient) + Family (blue gradient) horizontal row
- Tab bar: All / Amigos / Oficial (underline indicator)
- List items: Avatar with online dot, name, last message preview, time, unread badge
- Voice messages show mini waveform + duration instead of text preview

### 2. Global Chat Page

- Full-page group chat, large member count in header
- Chat bubbles with avatar left-aligned
- Floating reaction icons animation (hearts, fire)
- Message input with emoji/gift/mic buttons

### 3. Family Chat Page

- Header: Family name + member count + add member button
- Family group card with gradient background + member avatar pile
- Member list section with online status
- Chat area below members (or tabbed: Chat / Members)

### 4. Family Voice Lounge

- Speaker grid (3 columns), similar to Live Now Party Room
- Audience strip below speakers
- Mute/unmute indicators on avatars
- Bottom dock: Games / Gift / Mic / Reactions / Hand raise

### 5. Official Messages Page

- List of official announcements / events
- Each item: banner image, title, date, "Nuevo" badge
- Tapping item navigates to Event Detail
- Read-only, no reply input

### 6. Official Event Detail

- Hero banner image at top
- Event title, date, location
- Description text
- CTA button ("Join Event" / "Learn More")
- Share button

### 7. Private Chat Page

- Header: Back arrow, avatar + name + online status, more options
- Message list: incoming (left, gray bubble) / outgoing (right, purple bubble)
- Time grouping headers ("Hoy", "Ayer")
- Input bar: emoji button, text field, gift button, send/mic button
- Gift messages render as special decorated bubbles

### 8. Private Chat First Contact

- Shown when opening a conversation with no prior messages
- Suggested icebreaker topics as clickable cards
- Or a warm welcome prompt
- After selection/tap, transitions to normal Private Chat Page

---

## Error Handling

| Scenario | Behavior |
|----------|----------|
| Load failure | Inline error message + retry button in body |
| Send failure | Message bubble shows `failed` status, tap to retry |
| Empty list | Center illustration + "No hay mensajes aun" + CTA |
| First contact | Auto-route to `first-contact` page when `messages.isEmpty` |

---

## Dependencies on Other Modules

- `ShellBloc`: `unreadMessageCount` must sync from `MessageBloc` total unread
- `DiscoverBloc`: May share `RoomEntity` concepts for family/global chat, but no direct coupling
- `AuthBloc`: `currentUser.id` needed as `senderId` when sending messages

---

## M4a → M4b Handoff

M4b will extend `MessageEntity` with:
- Voice call metadata
- Gift details (cost, sender animation)
- Icebreaker card data

M4b will add pages as overlays/modals within `PrivateChatPage` rather than new routes where possible.
