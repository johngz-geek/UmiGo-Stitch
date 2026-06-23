# Discover Feature

Main discovery tab — voice matching, party rooms, quick chat, map, trending, hashtags.

## Pages (22 files)

| Page | Route |
|------|-------|
| `discover_main_page.dart` | `/discover` (tab root) |
| `voice_match_radar_page.dart` | `/discover/voice-match-radar` |
| `voice_match_success_page.dart` | `/discover/voice-match-success` |
| `voice_call_icebreaker_page.dart` | `/discover/voice-call-icebreaker` |
| `voice_call_summary_page.dart` | `/discover/voice-call-summary` |
| `live_now_party_room_page.dart` | `/discover/live-party-room` |
| `live_now_popup_page.dart` | `/discover/live-now-popup` |
| `quick_chat_list_page.dart` | `/discover/quick-chat-list` |
| `quick_chat_conversation_page.dart` | `/discover/quick-chat-conversation` |
| `quick_chat_match_success_page.dart` | `/discover/quick-chat-match-success` |
| `quick_chat_end_page.dart` | `/discover/quick-chat-end` |
| `discover_map_full_page.dart` | `/discover/map-full` |
| `location_chat_page.dart` | `/discover/location-chat` |
| `trending_popup_page.dart` | `/discover/trending-popup` |
| `hashtag_popup_page.dart` | `/discover/hashtag-popup` |
| `hashtag_search_results_page.dart` | `/discover/hashtag-search` |
| `hashtag_filter_sheet.dart` | sheet overlay |
| `game_match_gaming_room_page.dart` | `/discover/game-match` |
| `first_reply_celebration_overlay.dart` | overlay |
| `pin_shout_sheet.dart` | sheet overlay |

## State

`DiscoverBloc` manages rooms, voice matching, trends, and hashtags.

## Key entities

`RoomEntity` — used across discover and message features for room data.
