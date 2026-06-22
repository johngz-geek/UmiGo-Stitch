# M5b Profile Extended Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build 8 Profile sub-pages linked from the Profile Main action grid: Wallet (Assets + Withdrawal), Tasks, Gifts, Medals, Hall of Fame, Moments, Visitor Log, and Voice Match History.

**Architecture:** Extend the existing Clean Architecture profile module with new domain entities, repository interfaces, mock implementations, and presentation pages. Each sub-page is a self-contained Flutter page; simple ones use local `StatefulWidget` state while list-heavy pages use dedicated `Bloc`/`Cubit`. Wire all action-grid buttons in `profile_main_page.dart` to their new routes.

**Tech Stack:** Flutter 3.22+, flutter_bloc, freezed, go_router, injectable, get_it

## Global Constraints

- Flutter 3.22+ with Dart 3
- Use `withValues(alpha:)` — never `withOpacity()`
- Dark mode only (`Color(0xFF0B0B0E)` background, `Color(0xFF1A1A24)` surface)
- Freezed private class names require `dynamic` parameter types in bloc handlers when referenced across files
- Mock repository pattern — no backend integration
- Run `flutter pub run build_runner build --delete-conflicting-outputs` after any freezed change
- Run `flutter analyze` before every commit; 0 errors, 0 warnings required
- All user-facing strings MUST use `AppLocalizations.of(context)!` (ARB keys), never hardcoded literals
- English is the default fallback language
- Frequent commits — one per task minimum

---

## File Structure

| File | Responsibility |
|------|---------------|
| `lib/features/profile/domain/entities/wallet_entity.dart` | Wallet balance + transaction |
| `lib/features/profile/domain/entities/task_entity.dart` | Daily/weekly task with progress |
| `lib/features/profile/domain/entities/gift_entity.dart` | Received gift item |
| `lib/features/profile/domain/entities/medal_entity.dart` | Achievement medal |
| `lib/features/profile/domain/entities/hall_of_fame_entity.dart` | Leaderboard entry |
| `lib/features/profile/domain/entities/moment_entity.dart` | Profile moment post |
| `lib/features/profile/domain/entities/visitor_entity.dart` | Visitor log entry |
| `lib/features/profile/domain/entities/voice_match_history_entity.dart` | Call history entry |
| `lib/features/profile/domain/repositories/*_repository.dart` | Interfaces for each sub-feature |
| `lib/features/profile/data/repositories/*_mock_repository_impl.dart` | Mock data implementations |
| `lib/features/profile/presentation/bloc/wallet_bloc.dart` + event + state | Wallet tab state |
| `lib/features/profile/presentation/bloc/tasks_bloc.dart` + event + state | Tasks list + claim |
| `lib/features/profile/presentation/pages/wallet_page.dart` | My Assets (coins/diamonds tabs + transactions) |
| `lib/features/profile/presentation/pages/withdrawal_page.dart` | Withdrawal confirmation flow |
| `lib/features/profile/presentation/pages/tasks_page.dart` | Task list with progress and claim |
| `lib/features/profile/presentation/pages/gifts_page.dart` | Gift collection grid |
| `lib/features/profile/presentation/pages/medals_page.dart` | Medals grid/list |
| `lib/features/profile/presentation/pages/hall_of_fame_page.dart` | Leaderboard tabs (charm/battle) |
| `lib/features/profile/presentation/pages/profile_moments_page.dart` | User's moments feed |
| `lib/features/profile/presentation/pages/visitor_log_page.dart` | Visitor list |
| `lib/features/profile/presentation/pages/voice_match_history_page.dart` | Voice match call history |
| `lib/features/profile/presentation/widgets/transaction_list_item.dart` | Reusable transaction row |
| `lib/features/profile/presentation/widgets/task_card.dart` | Reusable task row with progress |
| `lib/features/profile/presentation/widgets/gift_card.dart` | Reusable gift grid item |
| `lib/features/profile/presentation/widgets/medal_card.dart` | Reusable medal item |
| `lib/features/profile/presentation/widgets/hall_of_fame_item.dart` | Reusable leaderboard row |
| `lib/features/profile/presentation/widgets/moment_card.dart` | Reusable moment card |
| `lib/features/profile/presentation/widgets/visitor_list_item.dart` | Reusable visitor row |
| `lib/features/profile/presentation/widgets/voice_match_history_item.dart` | Reusable history row |
| `lib/app.dart` | Add all new routes |
| `lib/l10n/app_en.arb` | Add ARB keys for all new pages |
| `lib/l10n/app_es.arb` / `app_pt.arb` | Spanish / Portuguese translations |
| `lib/features/profile/presentation/pages/profile_main_page.dart` | Wire action-grid `onPressed` to routes |

---

### Task 1: Extend Domain & Data Layer for M5b

**Files:**
- Create: `lib/features/profile/domain/entities/wallet_entity.dart`
- Create: `lib/features/profile/domain/entities/task_entity.dart`
- Create: `lib/features/profile/domain/entities/gift_entity.dart`
- Create: `lib/features/profile/domain/entities/medal_entity.dart`
- Create: `lib/features/profile/domain/entities/hall_of_fame_entity.dart`
- Create: `lib/features/profile/domain/entities/moment_entity.dart`
- Create: `lib/features/profile/domain/entities/visitor_entity.dart`
- Create: `lib/features/profile/domain/entities/voice_match_history_entity.dart`
- Create: `lib/features/profile/domain/repositories/wallet_repository.dart`
- Create: `lib/features/profile/domain/repositories/tasks_repository.dart`
- Create: `lib/features/profile/domain/repositories/gifts_repository.dart`
- Create: `lib/features/profile/domain/repositories/medals_repository.dart`
- Create: `lib/features/profile/domain/repositories/hall_of_fame_repository.dart`
- Create: `lib/features/profile/domain/repositories/moments_repository.dart`
- Create: `lib/features/profile/domain/repositories/visitors_repository.dart`
- Create: `lib/features/profile/domain/repositories/voice_match_history_repository.dart`
- Create: `lib/features/profile/data/repositories/wallet_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/tasks_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/gifts_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/medals_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/hall_of_fame_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/moments_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/visitors_mock_repository_impl.dart`
- Create: `lib/features/profile/data/repositories/voice_match_history_mock_repository_impl.dart`
- Create: `lib/features/profile/presentation/bloc/wallet_bloc.dart` + `wallet_event.dart` + `wallet_state.dart`
- Create: `lib/features/profile/presentation/bloc/tasks_bloc.dart` + `tasks_event.dart` + `tasks_state.dart`
- Modify: `lib/injection.dart`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: Existing `profile_repository.dart` patterns, `@injectable`, `@lazySingleton`
- Produces: `WalletRepository`, `TasksRepository`, `GiftsRepository`, `MedalsRepository`, `HallOfFameRepository`, `MomentsRepository`, `VisitorsRepository`, `VoiceMatchHistoryRepository` — all with `get*()` returning `Future<Either<Failure, List<T>>>` or `Future<Either<Failure, T>>`. Mock implementations return static lists with 5-8 items each. `WalletBloc` and `TasksBloc` emit loaded lists.

**Step 1: Create entities**

Create each entity as a plain Dart class with `Equatable`:

```dart
// wallet_entity.dart
class WalletEntity extends Equatable {
  final int coins;
  final int diamonds;
  final List<TransactionEntity> transactions;
  const WalletEntity({required this.coins, required this.diamonds, required this.transactions});
  @override
  List<Object?> get props => [coins, diamonds, transactions];
}

class TransactionEntity extends Equatable {
  final String id;
  final String title;
  final int amount;
  final bool isIncome;
  final DateTime date;
  const TransactionEntity({required this.id, required this.title, required this.amount, required this.isIncome, required this.date});
  @override
  List<Object?> get props => [id, title, amount, isIncome, date];
}
```

Similar pattern for:
- `TaskEntity`: id, title, description, totalSteps, currentSteps, rewardCoins, isCompleted, isClaimed
- `GiftEntity`: id, name, imageUrl, senderName, senderAvatar, receivedAt
- `MedalEntity`: id, name, description, iconUrl, isUnlocked, unlockedAt
- `HallOfFameEntity`: id, rank, userName, avatarUrl, score, level
- `MomentEntity`: id, imageUrl, caption, likes, comments, createdAt
- `VisitorEntity`: id, userName, avatarUrl, visitedAt, isNew
- `VoiceMatchHistoryEntity`: id, userName, avatarUrl, durationSeconds, calledAt, isOutgoing

**Step 2: Create repository interfaces**

Each interface is an abstract class with one or two methods, e.g.:

```dart
abstract class WalletRepository {
  Future<Either<Failure, WalletEntity>> getWallet();
}
```

**Step 3: Create mock implementations**

Each mock repository returns static data with 5-8 items. Use `@LazySingleton(as: WalletRepository)` etc. Import `package:injectable/injectable.dart` and existing `Failure` from core.

**Step 4: Create WalletBloc and TasksBloc**

Use freezed for events and states. `WalletBloc` handles `loadWallet` → emits `isLoading` then `wallet` + `transactions`. `TasksBloc` handles `loadTasks` and `claimTask(id)` → emits updated list with `isClaimed=true`.

**Step 5: Register in injection.dart**

Add `@lazySingleton` imports for all new mock repositories so `get_it` can resolve them.

**Step 6: Run analyze and commit**

```bash
flutter analyze
```
Expected: 0 errors, 0 warnings.

---

### Task 2: Wallet Pages (My Assets + Withdrawal)

**Files:**
- Create: `lib/features/profile/presentation/pages/wallet_page.dart`
- Create: `lib/features/profile/presentation/pages/withdrawal_page.dart`
- Create: `lib/features/profile/presentation/widgets/transaction_list_item.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `WalletBloc`, `WalletEntity`, `TransactionEntity`, `AppLocalizations`
- Produces: `/profile/wallet` route, `/profile/wallet/withdrawal` route

**Step 1: Build WalletPage**

A `StatefulWidget` or `BlocProvider` page with:
- AppBar title: `l10n.wallet`
- Two tabs (Coins / Diamonds) using `DefaultTabController` or local state
- Top balance card showing coin count and diamond count with gradient background
- TabBarView with transaction list for each currency
- Each transaction uses `TransactionListItem` widget

**Step 2: Build WithdrawalPage**

Simple form page:
- AppBar title: `l10n.withdraw`
- Withdrawal method selector (mock)
- Amount input field
- Confirmation button
- Show success SnackBar on tap

**Step 3: Add routes**

In `app.dart`:
```dart
GoRoute(path: '/profile/wallet', builder: (_, __) => BlocProvider(create: (_) => getIt<WalletBloc>(), child: const WalletPage())),
GoRoute(path: '/profile/wallet/withdrawal', builder: (_, __) => const WithdrawalPage()),
```

**Step 4: Add ARB keys**

Add to all three ARB files:
```json
"wallet": "Wallet",
"withdraw": "Withdraw",
"coins": "Coins",
"diamonds": "Diamonds",
"withdrawalMethod": "Withdrawal Method",
"amount": "Amount",
"confirm": "Confirm",
"withdrawalSuccess": "Withdrawal request submitted"
```

Translate to Spanish and Portuguese.

**Step 5: Run analyze and commit**

---

### Task 3: Tasks Page

**Files:**
- Create: `lib/features/profile/presentation/pages/tasks_page.dart`
- Create: `lib/features/profile/presentation/widgets/task_card.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `TasksBloc`, `TaskEntity`, `AppLocalizations`
- Produces: `/profile/tasks` route

**Step 1: Build TasksPage**

BlocProvider page with:
- AppBar title: `l10n.tasks`
- Daily / Weekly tabs
- List of `TaskCard` items

**Step 2: Build TaskCard**

Each card shows:
- Title and description
- Linear progress indicator (`currentSteps / totalSteps`)
- Reward coins badge
- "Claim" button (disabled if not completed or already claimed)
- On claim, dispatch `TasksEvent.claimTask(task.id)`

**Step 3: Add route**

```dart
GoRoute(path: '/profile/tasks', builder: (_, __) => BlocProvider(create: (_) => getIt<TasksBloc>(), child: const TasksPage())),
```

**Step 4: Add ARB keys**

```json
"dailyTasks": "Daily Tasks",
"weeklyTasks": "Weekly Tasks",
"claim": "Claim",
"claimed": "Claimed",
"taskReward": "+{coins} coins",
"@taskReward": {"placeholders": {"coins": {"type": "int"}}}
```

Translate to Spanish and Portuguese.

**Step 5: Run analyze and commit**

---

### Task 4: Gifts Collection Page

**Files:**
- Create: `lib/features/profile/presentation/pages/gifts_page.dart`
- Create: `lib/features/profile/presentation/widgets/gift_card.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `GiftsRepository`, `GiftEntity`, `AppLocalizations`
- Produces: `/profile/gifts` route

**Step 1: Build GiftsPage**

A `StatefulWidget` that loads mock gifts in `initState`:
- AppBar title: `l10n.gifts`
- GridView with 2 columns showing gift cards
- Show empty state if list is empty

**Step 2: Build GiftCard**

Container with:
- Gift image (NetworkImage or Icon fallback)
- Gift name
- Sender name + avatar
- Received date

**Step 3: Add route**

```dart
GoRoute(path: '/profile/gifts', builder: (_, __) => const GiftsPage()),
```

**Step 4: Add ARB keys**

```json
"giftsReceived": "Gifts Received",
"fromSender": "From {sender}",
"@fromSender": {"placeholders": {"sender": {"type": "String"}}},
"noGiftsYet": "No gifts yet"
```

**Step 5: Run analyze and commit**

---

### Task 5: Medals Page

**Files:**
- Create: `lib/features/profile/presentation/pages/medals_page.dart`
- Create: `lib/features/profile/presentation/widgets/medal_card.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `MedalsRepository`, `MedalEntity`, `AppLocalizations`
- Produces: `/profile/medals` route

**Step 1: Build MedalsPage**

StatefulWidget loading mock medals:
- AppBar title: `l10n.medals`
- GridView with 3 columns
- Filter tabs: All / Unlocked / Locked

**Step 2: Build MedalCard**

- Circular medal icon with gradient or grayed out if locked
- Medal name below
- Lock overlay/icon for locked medals

**Step 3: Add route**

```dart
GoRoute(path: '/profile/medals', builder: (_, __) => const MedalsPage()),
```

**Step 4: Add ARB keys**

```json
"allMedals": "All",
"unlocked": "Unlocked",
"locked": "Locked",
"medalLocked": "Locked"
```

**Step 5: Run analyze and commit**

---

### Task 6: Hall of Fame Page

**Files:**
- Create: `lib/features/profile/presentation/pages/hall_of_fame_page.dart`
- Create: `lib/features/profile/presentation/widgets/hall_of_fame_item.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `HallOfFameRepository`, `HallOfFameEntity`, `AppLocalizations`
- Produces: `/profile/hall-of-fame` route

**Step 1: Build HallOfFamePage**

StatefulWidget with:
- AppBar title: `l10n.hallOfFame`
- Tabs: Charm / Battle
- Top 3 podium cards (gold/silver/bronze styling)
- List below with rank, avatar, name, score, level

**Step 2: Build HallOfFameItem**

Row showing:
- Rank number (with crown/icon for top 3)
- CircleAvatar
- Name + level
- Score badge

**Step 3: Add route**

```dart
GoRoute(path: '/profile/hall-of-fame', builder: (_, __) => const HallOfFamePage()),
```

**Step 4: Add ARB keys**

```json
"charmRanking": "Charm Ranking",
"battleRanking": "Battle Ranking",
"rank": "Rank",
"score": "Score"
```

**Step 5: Run analyze and commit**

---

### Task 7: Profile Moments Page

**Files:**
- Create: `lib/features/profile/presentation/pages/profile_moments_page.dart`
- Create: `lib/features/profile/presentation/widgets/moment_card.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `MomentsRepository`, `MomentEntity`, `AppLocalizations`
- Produces: `/profile/moments` route

**Step 1: Build ProfileMomentsPage**

StatefulWidget with:
- AppBar title: `l10n.moments`
- GridView or ListView of moment cards
- Each moment shows image, caption, likes count, comments count, date

**Step 2: Build MomentCard**

Card with:
- Square image (clip RRect 12)
- Caption text (1 line, ellipsis)
- Row with like icon + count, comment icon + count

**Step 3: Add route**

```dart
GoRoute(path: '/profile/moments', builder: (_, __) => const ProfileMomentsPage()),
```

**Step 4: Add ARB keys**

```json
"myMoments": "My Moments",
"likesCount": "{count} likes",
"@likesCount": {"placeholders": {"count": {"type": "int"}}},
"commentsCount": "{count} comments",
"@commentsCount": {"placeholders": {"count": {"type": "int"}}}
```

**Step 5: Run analyze and commit**

---

### Task 8: Visitor Log + Voice Match History Pages

**Files:**
- Create: `lib/features/profile/presentation/pages/visitor_log_page.dart`
- Create: `lib/features/profile/presentation/widgets/visitor_list_item.dart`
- Create: `lib/features/profile/presentation/pages/voice_match_history_page.dart`
- Create: `lib/features/profile/presentation/widgets/voice_match_history_item.dart`
- Modify: `lib/app.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `VisitorsRepository`, `VoiceMatchHistoryRepository`, `AppLocalizations`
- Produces: `/profile/visitors` route, `/profile/voice-history` route

**Step 1: Build VisitorLogPage**

StatefulWidget with:
- AppBar title: `l10n.visitorLog`
- ListView of `VisitorListItem`
- Each item: avatar, name, visit time, "New" badge if `isNew`

**Step 2: Build VoiceMatchHistoryPage**

StatefulWidget with:
- AppBar title: `l10n.voiceMatchHistory`
- ListView of `VoiceMatchHistoryItem`
- Each item: avatar, name, call direction icon (incoming/outgoing), duration, date

**Step 3: Add routes**

```dart
GoRoute(path: '/profile/visitors', builder: (_, __) => const VisitorLogPage()),
GoRoute(path: '/profile/voice-history', builder: (_, __) => const VoiceMatchHistoryPage()),
```

**Step 4: Add ARB keys**

```json
"visitorLog": "Visitor Log",
"voiceMatchHistory": "Voice Match History",
"newVisitor": "New",
"durationMinutes": "{min} min",
"@durationMinutes": {"placeholders": {"min": {"type": "int"}}},
"incoming": "Incoming",
"outgoing": "Outgoing"
```

**Step 5: Run analyze and commit**

---

### Task 9: Wire Profile Main Action Grid + Build

**Files:**
- Modify: `lib/features/profile/presentation/pages/profile_main_page.dart`
- Modify: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Modify: `lib/app.dart` (if any missing imports)
- Test: `flutter build apk --debug`

**Interfaces:**
- Consumes: All new page routes, `AppLocalizations`
- Produces: Functional navigation from Profile Main to all 8 sub-pages

**Step 1: Wire action grid buttons**

In `profile_main_page.dart`, `_ActionGrid` items currently have no-op `onTap`. Update each to push the correct route:

```dart
(wallet) => context.push('/profile/wallet'),
(level)   => context.push('/profile/level'),   // already wired
(tasks)   => context.push('/profile/tasks'),
(store)   => () {}, // deferred to M5c
(gifts)   => context.push('/profile/gifts'),
(medals)  => context.push('/profile/medals'),
(moments) => context.push('/profile/moments'),
(hall)    => context.push('/profile/hall-of-fame'),
```

Also wire the top-row icon buttons:
- Visibility icon → `context.push('/profile/visitors')`
- QR code icon → no-op (keep)
- Settings icon → already wired

**Step 2: Add any missing ARB keys**

Ensure all three ARB files have keys for every label used in the new pages. No hardcoded strings should remain in the new page files.

**Step 3: Final analyze and build**

```bash
flutter analyze
flutter build apk --debug
```
Expected: analyze 0 errors, 0 warnings; build SUCCESS.

**Step 4: Commit**

```bash
git add .
git commit -m "feat(profile): wire profile main action grid navigation to M5b pages"
```

---

## Self-Review

1. **Spec coverage:** All 8 sub-pages from the Profile Main action grid are covered (Wallet, Tasks, Gifts, Medals, Hall of Fame, Moments, Visitor Log, Voice Match History). Store is intentionally deferred to M5c.
2. **Placeholder scan:** No TBD/TODO/implement-later placeholders.
3. **Type consistency:** All repository methods return `Future<Either<Failure, T>>` matching existing patterns. Bloc events/states use freezed. All routes use `GoRoute` matching existing `app.dart` patterns.
