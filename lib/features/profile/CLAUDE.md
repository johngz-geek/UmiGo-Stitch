# Profile Feature

Profile tab ("Me") — main page, settings hub, wallet, gifts, medals, hall of fame, tasks, moments, visitors, voice match history.

## Pages (19 files)

| Page | Route | Batch |
|------|-------|-------|
| `profile_main_page.dart` | `/profile` (tab root) | M5a |
| `edit_profile_page.dart` | `/profile/edit` | M5a |
| `settings_page.dart` | `/profile/settings` | M5a |
| `account_settings_page.dart` | `/profile/settings/account` | M5a |
| `theme_appearance_page.dart` | `/profile/settings/theme` | M5a |
| `privacy_settings_page.dart` | `/profile/settings/privacy` | M5a |
| `notification_settings_page.dart` | `/profile/settings/notifications` | M5a |
| `language_settings_page.dart` | `/profile/settings/language` | M5a |
| `blocked_users_page.dart` | `/profile/settings/blocked-users` | M5a |
| `about_us_page.dart` | `/profile/about-us` | M5a |
| `level_hub_page.dart` | `/profile/level-hub` | M5a |
| `wallet_page.dart` | `/profile/wallet` | M5b |
| `withdrawal_page.dart` | `/profile/wallet/withdrawal` | M5b |
| `tasks_page.dart` | `/profile/tasks` | M5b |
| `gifts_page.dart` | `/profile/gifts` | M5b |
| `medals_page.dart` | `/profile/medals` | M5b |
| `hall_of_fame_page.dart` | `/profile/hall-of-fame` | M5b |
| `profile_moments_page.dart` | `/profile/moments` | M5b |
| `visitor_log_page.dart` | `/profile/visitors` | M5b |

## Blocs

| Bloc | Purpose |
|------|---------|
| `ProfileBloc` | User profile CRUD |
| `LocaleCubit` | Language switching (en/es/pt) |
| `WalletBloc` | Coin balance, transactions, withdrawal |
| `TasksBloc` | Daily/weekly tasks, rewards |

## Domain (M5b entities)

`WalletTransactionEntity`, `UserTaskEntity`, `GiftEntity`, `MedalEntity`, `HallOfFameEntity`, `MomentEntity`, `VisitorEntity`, `VoiceMatchHistoryEntity`

## Conventions

- All data from mock repositories (no backend)
- `_ActionGrid` in `profile_main_page.dart` wires 8 grid items to routes via `context.push()`
- Settings sub-pages grouped under `/profile/settings/`
