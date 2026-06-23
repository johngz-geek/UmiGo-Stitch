# Message Feature

Chat and messaging — private chat, global chat, family chat, official messages, 1-on-1 voice calls.

## Pages (10 files)

| Page | Route |
|------|-------|
| `message_main_page.dart` | `/messages` (tab root) |
| `private_chat_page.dart` | `/messages/private-chat` |
| `private_chat_first_contact_page.dart` | `/messages/private-chat-first` |
| `global_chat_page.dart` | `/messages/global-chat` |
| `family_chat_page.dart` | `/messages/family-chat` |
| `family_voice_lounge_page.dart` | `/messages/family-voice-lounge` |
| `official_messages_page.dart` | `/messages/official` |
| `official_event_detail_page.dart` | `/messages/official-event-detail` |
| `one_on_one_voice_call_page.dart` | `/messages/one-on-one-call` |

## State

`MessageBloc` manages conversations, messages, reactions, and media sharing.

## Key entities

`ConversationEntity` — shared across message feature for chat data.
