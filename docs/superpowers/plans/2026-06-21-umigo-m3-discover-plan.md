# UmiGo M3 Discover 模块实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task.

**Goal:** 完整实现 Discover 模块的 23 个高保真屏幕，包括地图发现、语音匹配、快速聊天、游戏匹配房。

**Architecture:** 基于 M0-M2 已搭建的 Flutter + Bloc + GoRouter + DI 架构。地图使用 Mapbox Maps Flutter SDK（`mapbox_maps_flutter`）。所有数据层继续使用 Mock Repository，保证 UI 还原度优先。

**Tech Stack:** Flutter 3.22+, flutter_bloc, mapbox_maps_flutter, go_router, get_it, injectable, freezed

## Global Constraints

- 仅 Dark Mode，颜色严格遵循 `AppColors` Token
- 所有新屏幕必须使用 `GoRouter` 声明式路由
- 所有新状态类使用 `freezed` 生成
- Repository 必须抽象接口 + Mock 实现
- 文件命名：小写 + 下划线
- 提交信息前缀：`feat:`, `fix:`
- 每次任务完成后 `git commit`

---

## 模块依赖

```
M3 Discover
  ├── M0 基础框架 (已就绪)
  ├── M1 Auth (已就绪)
  └── M2 App Shell (已就绪)
```

---

## 屏幕清单与分组

### 分组 1: Discover 主屏 + 地图基础 (4 屏)
| 屏幕 | 文件名 | 说明 |
|------|--------|------|
| Discover 主屏 | `discover_main_page.dart` | 搜索栏 + 分类标签 + 地图缩略/列表切换 |
| 地图收起 | `discover_map_collapsed.dart` | 底部小地图预览 |
| 地图全展开 | `discover_map_full_page.dart` | Mapbox 全屏地图 |
| 地图 Overview | `discover_map_overview.dart` | 地图主态，所有上层弹窗的底座 |

### 分组 2: 地图弹窗与交互 (8 屏)
| 屏幕 | 文件名 | 说明 |
|------|--------|------|
| Hashtag Filter | `hashtag_filter_sheet.dart` | 底部弹窗，标签过滤 |
| Hashtag Popup | `hashtag_popup.dart` | 标签气泡提示 |
| Hashtag Search Results | `hashtag_search_results_page.dart` | 搜索结果列表 |
| Live Now Popup | `live_now_popup.dart` | 地图上 Live 房间气泡 |
| Live Now Joined Party | `live_now_joined_party.dart` | 已加入派对提示 |
| Location Chat | `location_chat_page.dart` | 位置聊天室 |
| Pin Shout | `pin_shout_sheet.dart` | 创建地图 shout |
| Trending Popup | `trending_popup.dart` | 热门趋势浮层 |

### 分组 3: 语音匹配 (5 屏)
| 屏幕 | 文件名 | 说明 |
|------|--------|------|
| Radar Search | `voice_match_radar_page.dart` | 雷达扫描动画 |
| Match Success | `voice_match_success_page.dart` | 匹配成功界面 |
| Call Icebreaker | `voice_call_icebreaker_page.dart` | 通话中界面 |
| Call End Summary | `voice_call_summary_page.dart` | 通话总结 |

### 分组 4: 快速聊天 (5 屏)
| 屏幕 | 文件名 | 说明 |
|------|--------|------|
| Quick Chat List | `quick_chat_list_page.dart` | 快速匹配列表 |
| Conversation | `quick_chat_conversation_page.dart` | 轻量对话界面 |
| Match Success | `quick_chat_match_success.dart` | 匹配成功弹窗 |
| Friend Request | `quick_chat_friend_request.dart` | 结束并加好友 |
| First Reply Celebration | `first_reply_celebration.dart` | 首次回复解锁动画 |

### 分组 5: 游戏匹配房 (1 屏)
| 屏幕 | 文件名 | 说明 |
|------|--------|------|
| Gaming Room | `game_match_gaming_room_page.dart` | 游戏匹配房间 |

---

## 新增目录结构

```
lib/features/discover/
├── domain/
│   ├── entities/
│   │   ├── room_entity.dart
│   │   ├── voice_match_entity.dart
│   │   └── quick_chat_entity.dart
│   ├── repositories/
│   │   └── discover_repository.dart
│   └── usecases/
│       ├── get_nearby_rooms.dart
│       ├── start_voice_match.dart
│       └── get_quick_chat_matches.dart
├── data/
│   ├── models/
│   │   ├── room_model.dart
│   │   ├── voice_match_model.dart
│   │   └── quick_chat_model.dart
│   └── repositories/
│       └── discover_mock_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── discover_bloc.dart
    │   ├── discover_event.dart
    │   └── discover_state.dart
    ├── pages/
    │   ├── discover_main_page.dart
    │   ├── discover_map_full_page.dart
    │   ├── voice_match_radar_page.dart
    │   ├── voice_match_success_page.dart
    │   ├── voice_call_icebreaker_page.dart
    │   ├── voice_call_summary_page.dart
    │   ├── quick_chat_list_page.dart
    │   ├── quick_chat_conversation_page.dart
    │   └── game_match_gaming_room_page.dart
    └── widgets/
        ├── discover_search_bar.dart
        ├── category_chips.dart
        ├── room_card.dart
        ├── map_marker_bubble.dart
        ├── hashtag_filter_sheet.dart
        ├── live_now_popup.dart
        ├── location_chat_pin.dart
        ├── trending_popup.dart
        ├── voice_radar_animation.dart
        ├── match_success_animation.dart
        ├── call_controls_overlay.dart
        └── quick_chat_bubble.dart
```

---

## 关键设计决策记录

| 时间戳 | 决策 | 选择 | 理由 |
|--------|------|------|------|
| 2026-06-21 | 地图 SDK | Mapbox Flutter (`mapbox_maps_flutter`) | 样式可深度定制，契合 Dark Mode |
| 2026-06-21 | 语音匹配范围 | 一次性做完 5 屏 | 用户体验完整闭环 |
| 2026-06-21 | 快速聊天边界 | 轻量 UI，无持久化 | 避免与 M4 Message 重复 |
| 2026-06-21 | 后端策略 | Mock Repository | UI 还原度优先 |

---

## 任务分解

### Task 1: Mapbox 集成与地图基础设施

**Files:**
- Modify: `pubspec.yaml` (add `mapbox_maps_flutter`)
- Create: `lib/features/discover/presentation/widgets/map_widget.dart`
- Create: `lib/features/discover/presentation/widgets/map_marker_bubble.dart`

**Steps:**
- [ ] Step 1: 确认 `mapbox_maps_flutter` 依赖已添加
- [ ] Step 2: 创建 `MapWidget` 封装组件（Dark Mode 样式配置）
- [ ] Step 3: 创建 `MapMarkerBubble`（地图上房间/用户气泡）
- [ ] Step 4: Commit

### Task 2: Discover 主屏 + 地图页面

**Files:**
- Create: `lib/features/discover/presentation/pages/discover_main_page.dart`
- Create: `lib/features/discover/presentation/pages/discover_map_full_page.dart`
- Create: `lib/features/discover/presentation/widgets/discover_search_bar.dart`
- Create: `lib/features/discover/presentation/widgets/category_chips.dart`
- Create: `lib/features/discover/presentation/widgets/room_card.dart`
- Modify: `lib/app.dart` (注册 Discover 路由)

**Steps:**
- [ ] Step 1: 实现 `DiscoverSearchBar`（搜索框 + 语音按钮）
- [ ] Step 2: 实现 `CategoryChips`（Voice Match / Quick Chat / Game 横向滚动标签）
- [ ] Step 3: 实现 `RoomCard`（房间信息卡片）
- [ ] Step 4: 实现 `DiscoverMainPage`（搜索栏 + 分类 + 房间列表/地图切换）
- [ ] Step 5: 实现 `DiscoverMapFullPage`（Mapbox 全屏 + 浮层按钮）
- [ ] Step 6: 注册路由 `/discover` 和 `/discover/map`
- [ ] Step 7: Commit

### Task 3: 地图弹窗与交互

**Files:**
- Create: `lib/features/discover/presentation/widgets/hashtag_filter_sheet.dart`
- Create: `lib/features/discover/presentation/widgets/live_now_popup.dart`
- Create: `lib/features/discover/presentation/widgets/location_chat_pin.dart`
- Create: `lib/features/discover/presentation/widgets/trending_popup.dart`
- Create: `lib/features/discover/presentation/pages/location_chat_page.dart`

**Steps:**
- [ ] Step 1: `HashtagFilterSheet`（底部弹窗，标签选择）
- [ ] Step 2: `LiveNowPopup`（地图上直播房间气泡卡片）
- [ ] Step 3: `LocationChatPin`（地图上可点击的聊天标记）
- [ ] Step 4: `TrendingPopup`（热门话题浮层）
- [ ] Step 5: `LocationChatPage`（位置聊天界面）
- [ ] Step 6: Commit

### Task 4: 语音匹配完整流程

**Files:**
- Create: `lib/features/discover/presentation/pages/voice_match_radar_page.dart`
- Create: `lib/features/discover/presentation/pages/voice_match_success_page.dart`
- Create: `lib/features/discover/presentation/pages/voice_call_icebreaker_page.dart`
- Create: `lib/features/discover/presentation/pages/voice_call_summary_page.dart`
- Create: `lib/features/discover/presentation/widgets/voice_radar_animation.dart`
- Create: `lib/features/discover/presentation/widgets/match_success_animation.dart`
- Create: `lib/features/discover/presentation/widgets/call_controls_overlay.dart`

**Steps:**
- [ ] Step 1: `VoiceRadarAnimation`（雷达扫描动效组件）
- [ ] Step 2: `VoiceMatchRadarPage`（雷达搜索界面）
- [ ] Step 3: `MatchSuccessAnimation`（匹配成功动效）
- [ ] Step 4: `VoiceMatchSuccessPage`（匹配成功界面）
- [ ] Step 5: `CallControlsOverlay`（通话控制按钮层）
- [ ] Step 6: `VoiceCallIcebreakerPage`（通话中界面，UI Mock）
- [ ] Step 7: `VoiceCallSummaryPage`（通话总结界面）
- [ ] Step 8: Commit

### Task 5: 快速聊天轻量界面

**Files:**
- Create: `lib/features/discover/presentation/pages/quick_chat_list_page.dart`
- Create: `lib/features/discover/presentation/pages/quick_chat_conversation_page.dart`
- Create: `lib/features/discover/presentation/widgets/quick_chat_bubble.dart`

**Steps:**
- [ ] Step 1: `QuickChatListPage`（快速匹配用户列表）
- [ ] Step 2: `QuickChatConversationPage`（轻量对话界面，底部输入框 + 消息气泡）
- [ ] Step 3: `QuickChatBubble`（聊天气泡组件）
- [ ] Step 4: Commit

### Task 6: 游戏匹配房

**Files:**
- Create: `lib/features/discover/presentation/pages/game_match_gaming_room_page.dart`

**Steps:**
- [ ] Step 1: 实现游戏匹配房界面
- [ ] Step 2: Commit

### Task 7: Discover Bloc + 数据层 + 路由整合

**Files:**
- Create: `lib/features/discover/domain/entities/room_entity.dart`
- Create: `lib/features/discover/domain/repositories/discover_repository.dart`
- Create: `lib/features/discover/data/models/room_model.dart`
- Create: `lib/features/discover/data/repositories/discover_mock_repository_impl.dart`
- Create: `lib/features/discover/presentation/bloc/discover_bloc.dart`
- Create: `lib/features/discover/presentation/bloc/discover_event.dart`
- Create: `lib/features/discover/presentation/bloc/discover_state.dart`
- Modify: `lib/app.dart`（注册所有 Discover 路由）
- Modify: `lib/injection.dart`（注入依赖）

**Steps:**
- [ ] Step 1: RoomEntity, DiscoverRepository 接口
- [ ] Step 2: RoomModel, DiscoverMockRepositoryImpl
- [ ] Step 3: DiscoverBloc, Event, State (freezed)
- [ ] Step 4: 注册所有路由到 AppRouter
- [ ] Step 5: 运行 `build_runner`
- [ ] Step 6: `flutter analyze`
- [ ] Step 7: `flutter build apk --debug`
- [ ] Step 8: Commit

---

## 执行交接

**计划已完成。执行方式：**

由于 M3 有 23 个屏幕，建议在当前会话中直接执行（代码对照 `project_ug/` 高保真设计图逐屏还原），保持任务边界和频繁提交。

是否开始执行？
