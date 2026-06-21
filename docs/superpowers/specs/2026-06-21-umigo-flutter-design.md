# UmiGo Flutter 完整应用设计规格文档

**版本:** v1.0  
**日期:** 2026-06-21  
**状态:** 待审查  

---

## 1. 项目概述

UmiGo 是一款面向 LATAM 市场的社交娱乐 App，核心功能包括：
- **Discover（发现）**：基于地图的社交发现、语音匹配、快速聊天、游戏匹配房
- **Moment（动态）**：用户动态流、发布动态、语音动态
- **Live（直播）**：语音直播间、PK 对战、礼物系统
- **Message（消息）**：私聊、家族群聊、官方通知、全局聊天
- **Me（我的）**：个人主页、等级系统、SVIP、钱包、Coin Store、设置全家桶

### 1.1 目标平台
- iOS 15.0+
- Android 8.0+
- 暂不支持 Web

### 1.2 设计语言
- **Dark Mode Only**：所有界面基于深色主题
- **主色**：紫色 `#8B5CF6` / `#7f13ec`
- **辅色**：橙色 `#F97316` / `#ff6b00`
- **背景**：`#0b0f19` / `#191022`
- **字体**：Plus Jakarta Sans（英文/数字），思源黑体或 Noto Sans（中文），Roboto（西文备选）
- **风格**：渐变丰富、玻璃拟态（Glassmorphism）、圆角卡片、动画密集

---

## 2. 技术栈

### 2.1 前端（Flutter）
| 层级 | 技术 |
|------|------|
| 框架 | Flutter 3.22+ |
| 状态管理 | `flutter_bloc` + `freezed` |
| 导航 | `go_router` |
| 依赖注入 | `get_it` + `injectable` |
| HTTP 客户端 | `dio` |
| WebSocket | `web_socket_channel` |
| 图片缓存 | `cached_network_image` |
| 本地存储 | `hive` |
| JSON 序列化 | `json_serializable` |

### 2.2 后端（Golang）
| 层级 | 技术 |
|------|------|
| 框架 | `gin` |
| ORM | `gorm` v2 |
| 数据库驱动 | `pgx` (PostgreSQL) |
| WebSocket | `gorilla/websocket` |
| 认证 | `golang-jwt/jwt` |
| 配置 | `viper` |
| 日志 | `zap` |

### 2.3 数据库与基础设施
| 层级 | 技术 |
|------|------|
| 数据库 | Supabase PostgreSQL |
| 对象存储 | Supabase Storage |
| 缓存 | Redis（可选，V2 引入） |
| 消息队列 | 初期用 PostgreSQL + Golang worker，后期引入 RabbitMQ/NATS |
| 部署 | Docker + Docker Compose（开发），后期 Kubernetes |

---

## 3. 模块划分（M0 ~ M9）

> **原则**：模块逐个完整实现。每个模块完成后，App 在该模块范围内是 100% 可运行的。未完成模块的入口提供 UI 占位 + Mock 数据，保证 App 始终可演示。

| 模块 | 名称 | 屏幕数 | 核心目标 |
|------|------|--------|----------|
| M0 | 基础框架 | 0 | 可编译的空壳 App，主题、路由、DI、网络层就绪 |
| M1 | Auth | 2+ | 登录、注册、OTP 闭环 |
| M2 | App Shell | 5 | 5 Tab 导航 + 各 Tab 主屏，可切换 |
| M3 | Discover | 23 | 地图、语音匹配、快速聊天、游戏匹配 |
| M4 | Message | 17 | 私聊、家族聊天、官方通知、全局聊天 |
| M5 | Live | 11 | 直播间列表、创建、语音房、PK、礼物 |
| M6 | Moment | 3 | 动态流、发布、语音动态 |
| M7 | Profile | 67 | 个人主页、设置全家桶、等级、勋章、任务、访客 |
| M8 | 经济与独立模块 | ~20 | Coin Store、Gift Shop、Wallet、SVIP、Family、QR、Share |
| M9 | 后端完善 + 真实音频 | 0 | Agora 集成、Push、Deep Link、性能优化 |

### 3.1 模块依赖关系

```
M0 (基础框架)
  └── M1 (Auth)
        └── M2 (App Shell)
              ├── M3 (Discover)
              ├── M4 (Message)
              ├── M5 (Live)
              ├── M6 (Moment)
              └── M7 (Profile)
                    └── M8 (经济与独立模块)
                          └── M9 (后端完善 + 真实音频)
```

### 3.2 屏幕完整清单

#### M1 — Auth（2+ 屏）
- `umigo_sign_in_screen` — 登录页
- `umigo_sign_up_screen` — 注册页
- OTP 验证页（从注册流程推断）

#### M2 — App Shell（5 屏）
- `umigo_discover_main_screen` — Discover 主屏
- `umigo_moment_main_screen` — Moment 主屏
- `umigo_live_main_screen` — Live 主屏
- `umigo_message_main_screen` — Message 主屏
- `umigo_user_profile_main_screen` — Profile 主屏

#### M3 — Discover（23 屏）
- `umigo_discover_main_screen`
- `umigo_discover_main_screen_map_collapsed`
- `umigo_discover_map_full_overview`
- `umigo_discover_map_full_hashtag_filter`
- `umigo_discover_map_full_hashtag_popup`
- `umigo_discover_map_full_hashtag_search_results`
- `umigo_discover_map_full_livenow_joined_party`
- `umigo_discover_map_full_livenow_popup_interface`
- `umigo_discover_map_full_location_chat_#cdmx`
- `umigo_discover_map_full_location_chat_pin_shout`
- `umigo_discover_map_full_location_chat_pinned_shout_created`
- `umigo_discover_map_full_location_chat_quick_recharge`
- `umigo_discover_map_full_trending_popup`
- `umigo_discover_quick_chat`
- `umigo_discover_quick_chat_conversation_interface`
- `umigo_discover_quick_chat_end_friend_request`
- `umigo_discover_quick_chat_first_reply_unlocked_celebration`
- `umigo_discover_quick_chat_match_success`
- `umigo_discover_voice_match_radar_search`
- `umigo_discover_voice_match_success`
- `umigo_discover_voice_match_call_icebreaker`
- `umigo_discover_voice_match_call_end_summary`
- `umigo_discover_game_match_gamingroom`

#### M4 — Message（17 屏）
- `umigo_message_main_screen`
- `umigo_message_private_chat_interface`
- `umigo_message_private_chat_first_contact`
- `umigo_message_private_chat_active_context`
- `umigo_message_private_chat_voice_call`
- `umigo_message_private_chat_voice_call_game`
- `umigo_message_private_chat_send_gift_popup`
- `umigo_message_private_chat_gift_received_notice`
- `umigo_message_private_chat_gift_thanks_quick_reaction`
- `umigo_message_private_chat_icebreaker_received_notification`
- `umigo_message_private_chat_incoming_icebreaker`
- `umigo_message_private_chat_icebreaker_card_swipe_animation`
- `umigo_message_family_chat`
- `umigo_message_family_chat_voice_lounge`
- `umigo_message_global_chat`
- `umigo_message_official`
- `umigo_message_official_event_detail`

#### M5 — Live（11 屏）
- `umigo_live_main_screen`
- `umigo_live_create_party_room`
- `umigo_live_create_go_live_success`
- `umigo_live_room_owner_plus_8_seat`
- `umigo_live_room_online_list`
- `umigo_live_room_contributors_rank`
- `umigo_live_room_send_gift_overlay`
- `umigo_live_room_settings_overlay`
- `umigo_live_room_invite_friends_overlay`
- `umigo_live_room_announcement_overlay`
- `umigo_live_room_PK_event`

#### M6 — Moment（3 屏）
- `umigo_moment_main_screen`
- `umigo_moment_new_moment_edit`
- `umigo_moment_record_voice_moment`

#### M7 — Profile（67 屏）
- `umigo_user_profile_main_screen`
- `umigo_user_profile_edit_profile`
- `umigo_user_profile_moment`
- `umigo_user_profile_settings`
- `umigo_user_profile_settings_account_settings`
- `umigo_user_profile_settings_account_settings_password`
- `umigo_user_profile_settings_account_settings_linked_social_accounts`
- `umigo_user_profile_settings_privacy`
- `umigo_user_profile_settings_notification`
- `umigo_user_profile_settings_language`
- `umigo_user_profile_settings_theme_appearance`
- `umigo_user_profile_settings_blocked_users`
- `umigo_user_profile_settings_delete_account`
- `umigo_user_profile_settings_about_us`
- `umigo_user_profile_settings_logout`
- `umigo_user_profile_level_charm_level`
- `umigo_user_profile_level_power_level`
- `umigo_user_profile_level_upgrade_tips`
- `umigo_user_profile_medals`
- `umigo_user_profile_tasks`
- `umigo_user_profile_visitor_log`
- `umigo_user_profile_visitor_mode`
- `umigo_user_profile_view_mode`
- `umigo_user_profile_voice_match_history`
- `umigo_user_profile_game_records`
- `umigo_user_profile_hall_of_fame`
- `umigo_user_profile_my_props`
- `umigo_user_profile_my_room`
- `umigo_user_profile_gift_collection`
- `umigo_user_profile_wallet_my_assets`
- `umigo_user_profile_wallet_withdrawal_confirmation`
- `umigo_user_profile_points_shop`
- `umigo_user_profile_shop`
- `umigo_user_profile_shop_game_store`
- `umigo_user_profile_shop_special_id_roomID`
- `umigo_user_profile_shop_special_id_userID`
- `umigo_user_profile_shop_special_id_bid_success`
- `umigo_user_profile_SVIP_center_SVIP1` ~ `SVIP10`
- `umigo_user_profile_family`
- `umigo_user_profile_family_create`
- `umigo_user_profile_family_create_interests_select`
- `umigo_user_profile_family_create_tag_editor`
- `umigo_user_profile_family_create_tag_applied`
- `umigo_user_profile_family_create_succeed`
- `umigo_user_profile_family_quick_join`
- `umigo_user_profile_family_profile`
- `umigo_user_profile_family_profile_gallery_shop`
- `umigo_user_profile_family_profile_game_night`
- `umigo_user_profile_family_profile_tier_promotion`
- `umigo_user_profile_join_agency`
- `umigo_user_profile_join_agency_apply`
- `umigo_user_profile_join_agency_application_submitted`
- `umigo_user_profile_join_agency_application_tracking`
- `umigo_user_profile_invitation`
- `umigo_user_profile_share_my_profile`

#### M8 — 经济与独立模块（~20 屏）
- `umigo_coin_store_coins`
- `umigo_coin_store_diamonds`
- `umigo_coin_store_diamonds_cashout_verify`
- `umigo_coin_store_diamonds_diamond2coin_exchange`
- `umigo_coin_store_game_coins`
- `umigo_store_giftshop`
- `umigo_friendship_bond_tracker`
- `umigo_tier_promotion_milestone_overlay`
- `umigo_qr_scanner`
- `umigo_share_others_profile`

---

## 4. 架构设计

### 4.1 整体架构图

```
┌─────────────────────────────────────────────────────────────┐
│                      Flutter App (iOS/Android)               │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────────────┐ │
│  │  Bloc   │  │  Bloc   │  │  Bloc   │  │     Bloc        │ │
│  │  Auth   │  │ Discover│  │  Chat   │  │     Live        │ │
│  └────┬────┘  └────┬────┘  └────┬────┘  └────────┬────────┘ │
│       │            │            │                 │          │
│  ┌────┴────────────┴────────────┴─────────────────┴────────┐ │
│  │              Repository Layer (抽象接口)                  │ │
│  │  AuthRepository | DiscoverRepository | ChatRepository    │ │
│  └────┬──────────────────────────────┬──────────────────────┘ │
│       │                            │                        │
│  ┌────┴────────────┐        ┌──────┴────────┐               │
│  │  Golang API     │        │  Local Cache  │               │
│  │  (REST + WS)    │        │  (Hive)       │               │
│  └────┬────────────┘        └───────────────┘               │
└───────┼──────────────────────────────────────────────────────┘
        │ HTTPS / WSS
┌───────┴──────────────────────────────────────────────────────┐
│                      Golang API Server                       │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────────────┐ │
│  │  Auth   │  │ Discover│  │  Chat   │  │     Live        │ │
│  │ Handler │  │ Handler │  │ Handler │  │    Handler      │ │
│  │ (Gin)   │  │ (Gin)   │  │ (Gin+WS)│  │  (Gin+WS)       │ │
│  └────┬────┘  └────┬────┘  └────┬────┘  └────────┬────────┘ │
│       │            │            │                 │          │
│  ┌────┴────────────┴────────────┴─────────────────┴────────┐ │
│  │              Service Layer (业务逻辑)                     │ │
│  └────┬──────────────────────────────┬──────────────────────┘ │
│       │                            │                        │
│  ┌────┴────────────┐        ┌──────┴────────┐               │
│  │  GORM (ORM)     │        │  Redis Cache  │               │
│  └────┬────────────┘        └───────────────┘               │
└───────┼──────────────────────────────────────────────────────┘
        │ SQL
┌───────┴──────────────────────────────────────────────────────┐
│                   Supabase PostgreSQL                        │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────────────┐ │
│  │  users  │  │  rooms  │  │ messages│  │  transactions   │ │
│  └─────────┘  └─────────┘  └─────────┘  └─────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

### 4.2 Flutter 目录结构

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + BlocObserver + GoRouter
├── injection.dart                    # GetIt + Injectable 初始化
├── config/
│   ├── theme.dart                    # ThemeData, ColorScheme, TextTheme
│   ├── constants.dart                # API Base URL, 超时时间, 分页大小
│   └── app_colors.dart               # UmiGo 品牌色、语义色 Token
├── core/
│   ├── errors/
│   │   ├── exceptions.dart           # ServerException, CacheException
│   │   └── failures.dart             # ServerFailure, CacheFailure (Bloc 层使用)
│   ├── network/
│   │   ├── dio_client.dart           # Dio 配置（拦截器、Token 刷新）
│   │   └── websocket_client.dart     # WebSocket 连接管理
│   ├── usecases/
│   │   └── usecase.dart              # UseCase 抽象基类
│   └── utils/
│       ├── debouncer.dart
│       └── extensions.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── repositories/
│   │   │   └── datasources/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── bloc/
│   │       ├── pages/
│   │       └── widgets/
│   ├── discover/
│   ├── live/
│   ├── message/
│   ├── moment/
│   └── profile/
└── shared/
    ├── widgets/                      # 全局通用组件
    │   ├── ug_button.dart
    │   ├── ug_card.dart
    │   ├── ug_avatar.dart
    │   ├── ug_gradient_text.dart
    │   ├── ug_bottom_sheet.dart
    │   ├── ug_toast.dart
    │   └── ug_loading_shimmer.dart
    └── models/                       # 跨 Feature 的模型
        ├── user_model.dart
        ├── room_model.dart
        └── gift_model.dart
```

### 4.3 Golang 目录结构

```
api/
├── cmd/
│   └── server/
│       └── main.go
├── internal/
│   ├── config/           # Viper 配置
│   ├── domain/           # 实体定义（User, Room, Message 等）
│   ├── handler/          # Gin HTTP Handlers
│   ├── service/          # 业务逻辑
│   ├── repository/       # 数据访问层（GORM）
│   ├── middleware/       # JWT, CORS, Rate Limit, Logger
│   ├── websocket/        # WS Hub, Room Manager
│   └── dto/              # Request/Response 结构体
├── pkg/
│   ├── database/         # PostgreSQL 连接池
│   ├── redis/            # Redis 客户端（预留）
│   ├── jwt/              # Token 生成与验证
│   └── logger/           # Zap 日志
├── migrations/           # PostgreSQL 迁移文件
├── scripts/              # 开发脚本
├── Dockerfile
└── docker-compose.yml
```

---

## 5. 数据模型与 Supabase Schema

### 5.1 核心实体关系图

```
users
 ├── profile (1:1)
 ├── rooms_created (1:N)
 ├── rooms_joined (M:N via room_participants)
 ├── messages_sent (1:N)
 ├── friendships (M:N via friendships)
 ├── blocks (1:N)
 ├── wallet (1:1)
 ├── levels (1:1)
 ├── svip (1:1)
 ├── families (M:N via family_members)
 └── moments (1:N)

rooms
 ├── participants (1:N)
 ├── messages (1:N)
 ├── gifts_log (1:N)
 └── pk_events (1:N)

families
 ├── members (1:N)
 ├── gallery (1:N)
 └── game_nights (1:N)
```

### 5.2 初始 Schema（M0~M2 阶段）

#### `users` — 用户主表
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE,
    password_hash VARCHAR(255),           -- 可选，若用手机 OTP 可为空
    username VARCHAR(50) UNIQUE,
    display_name VARCHAR(100),
    avatar_url TEXT,
    bio TEXT,
    gender VARCHAR(10),                   -- male, female, other
    birth_date DATE,
    country_code VARCHAR(5) DEFAULT 'MX', -- LATAM 默认墨西哥
    language VARCHAR(10) DEFAULT 'es',
    status VARCHAR(20) DEFAULT 'active',  -- active, suspended, deleted
    last_online_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);
```

#### `user_profiles` — 用户扩展资料
```sql
CREATE TABLE user_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    charm_level INT DEFAULT 1,
    power_level INT DEFAULT 1,
    charm_exp INT DEFAULT 0,
    power_exp INT DEFAULT 0,
    coins INT DEFAULT 0,
    diamonds INT DEFAULT 0,
    bond_points INT DEFAULT 0,
    total_gifts_received INT DEFAULT 0,
    total_gifts_sent INT DEFAULT 0,
    follower_count INT DEFAULT 0,
    following_count INT DEFAULT 0,
    friend_count INT DEFAULT 0,
    updated_at TIMESTAMPTZ DEFAULT now()
);
```

#### `refresh_tokens` — Token 刷新表
```sql
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now(),
    revoked_at TIMESTAMPTZ
);
CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
```

#### `rooms` — 直播间/语音房
```sql
CREATE TABLE rooms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(20) NOT NULL,            -- party, pk, private
    category VARCHAR(50),                 -- gaming, chat, music
    status VARCHAR(20) DEFAULT 'active',  -- active, closed, suspended
    max_seats INT DEFAULT 8,
    is_locked BOOLEAN DEFAULT FALSE,
    password_hash VARCHAR(255),
    background_url TEXT,
    language VARCHAR(10) DEFAULT 'es',
    country_code VARCHAR(5),
    lat DECIMAL(10,8),
    lng DECIMAL(11,8),
    participant_count INT DEFAULT 0,
    total_gifts INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX idx_rooms_status ON rooms(status);
CREATE INDEX idx_rooms_location ON rooms USING gist (point(lng, lat));
```

#### `room_participants` — 房间参与者
```sql
CREATE TABLE room_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id UUID NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    seat_number INT,                      -- 座位号，NULL 表示观众
    role VARCHAR(20) DEFAULT 'audience',  -- owner, admin, speaker, audience
    is_muted BOOLEAN DEFAULT TRUE,
    is_camera_on BOOLEAN DEFAULT FALSE,
    joined_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(room_id, user_id),
    UNIQUE(room_id, seat_number)
);
```

#### `messages` — 消息（私聊 + 群聊通用）
```sql
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id UUID REFERENCES rooms(id) ON DELETE CASCADE,     -- 群聊/房间消息
    sender_id UUID NOT NULL REFERENCES users(id),
    receiver_id UUID REFERENCES users(id),                    -- 私聊时填充
    type VARCHAR(20) NOT NULL,                                -- text, voice, image, gift, system
    content TEXT,
    media_url TEXT,
    duration INT,                                             -- 语音时长（秒）
    gift_id UUID,
    gift_count INT DEFAULT 1,
    is_read BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    reply_to UUID REFERENCES messages(id),
    created_at TIMESTAMPTZ DEFAULT now()
);
CREATE INDEX idx_messages_room ON messages(room_id, created_at DESC);
CREATE INDEX idx_messages_private ON messages(sender_id, receiver_id, created_at DESC);
```

#### `friendships` — 好友关系
```sql
CREATE TABLE friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    friend_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'pending',  -- pending, accepted, blocked
    bond_points INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id, friend_id)
);
CREATE INDEX idx_friendships_user ON friendships(user_id, status);
```

### 5.3 RLS（Row Level Security）策略

```sql
-- users: 用户只能读取自己的完整信息，读取其他用户的公开信息
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "users_public_read" ON users
    FOR SELECT USING (true);  -- 简化版，后续细化字段级权限

-- messages: 只能读取自己参与的消息
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "messages_private_read" ON messages
    FOR SELECT USING (
        sender_id = auth.uid() OR receiver_id = auth.uid()
    );

-- rooms: 公开房间可读取，私有房间需权限
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
CREATE POLICY "rooms_public_read" ON rooms
    FOR SELECT USING (status = 'active');
```

> **注：** 由于前端不直连 Supabase，RLS 策略在初期由 Golang API 层间接保障。若未来前端直连 Supabase Realtime，RLS 将生效。

---

## 6. API 契约设计

### 6.1 认证相关

#### POST `/api/v1/auth/register`
**Request:**
```json
{
  "phone": "+5215512345678",
  "country_code": "MX"
}
```
**Response (200):**
```json
{
  "success": true,
  "data": {
    "otp_expires_in": 300
  }
}
```

#### POST `/api/v1/auth/verify-otp`
**Request:**
```json
{
  "phone": "+5215512345678",
  "otp": "123456"
}
```
**Response (200):**
```json
{
  "success": true,
  "data": {
    "access_token": "eyJhbG...",
    "refresh_token": "dGhpcyB...",
    "expires_in": 3600,
    "user": {
      "id": "uuid",
      "username": null,
      "is_new_user": true
    }
  }
}
```

#### POST `/api/v1/auth/refresh`
**Request:**
```json
{
  "refresh_token": "dGhpcyB..."
}
```

### 6.2 用户相关

#### GET `/api/v1/users/me`
**Headers:** `Authorization: Bearer <access_token>`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "phone": "+5215512345678",
    "username": "carlos_99",
    "display_name": "Carlos",
    "avatar_url": "https://...",
    "bio": "Hola!",
    "profile": {
      "charm_level": 5,
      "power_level": 3,
      "coins": 1200,
      "diamonds": 50,
      "bond_points": 340
    }
  }
}
```

#### PUT `/api/v1/users/me`
更新用户资料（用户名、头像、Bio 等）。

### 6.3 发现相关（M3 预览）

#### GET `/api/v1/discover/rooms`
**Query:** `?lat=19.43&lng=-99.13&radius=5000&category=chat&limit=20`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "rooms": [
      {
        "id": "uuid",
        "title": "Noche de Karaoke",
        "type": "party",
        "category": "music",
        "participant_count": 6,
        "max_seats": 8,
        "owner": {
          "id": "uuid",
          "username": "maria_live",
          "avatar_url": "https://..."
        },
        "distance_meters": 1200,
        "lat": 19.432,
        "lng": -99.133
      }
    ]
  }
}
```

#### POST `/api/v1/discover/voice-match/join`
加入语音匹配队列。

**Request:**
```json
{
  "preferences": {
    "gender": "female",
    "min_age": 18,
    "max_age": 30,
    "language": "es"
  }
}
```

**Response (200):**
```json
{
  "success": true,
  "data": {
    "queue_id": "uuid",
    "estimated_wait_seconds": 15
  }
}
```

#### WebSocket `/ws/voice-match`
实时匹配状态推送（匹配中 → 匹配成功 → 对方挂断）。

### 6.4 聊天相关（M4 预览）

#### GET `/api/v1/conversations`
获取会话列表。

**Response (200):**
```json
{
  "success": true,
  "data": {
    "conversations": [
      {
        "id": "uuid",
        "type": "private",
        "unread_count": 3,
        "last_message": {
          "type": "text",
          "content": "Hola!",
          "created_at": "2026-06-21T10:00:00Z"
        },
        "participant": {
          "id": "uuid",
          "username": "ana_g",
          "avatar_url": "https://..."
        }
      }
    ]
  }
}
```

#### WebSocket `/ws/chat`
实时消息收发。协议：
```json
// Client → Server
{
  "action": "send_message",
  "payload": {
    "room_id": "uuid",
    "type": "text",
    "content": "Hola!"
  }
}

// Server → Client
{
  "event": "new_message",
  "payload": {
    "message_id": "uuid",
    "sender_id": "uuid",
    "type": "text",
    "content": "Hola!",
    "created_at": "2026-06-21T10:00:00Z"
  }
}
```

### 6.5 直播间相关（M5 预览）

#### POST `/api/v1/rooms`
创建房间。

#### GET `/api/v1/rooms/:id`
获取房间详情（含参与者列表）。

#### WebSocket `/ws/rooms/:id`
房间实时状态（人员进出、上麦/下麦、礼物动画、PK 进度）。

---

## 7. 第一阶段详细设计（M0 ~ M2）

### 7.1 M0 — 基础框架（预计 3~5 天）

**目标：** 可编译的空壳 App，包含完整主题系统和导航。

**交付物：**
1. Flutter 项目初始化（`flutter create`）
2. 依赖注入配置（`get_it` + `injectable`）
3. 主题系统：`AppColors`、`AppTextStyles`、`AppTheme`（Dark Mode Only）
4. 通用组件库初版：
   - `UgButton`（主按钮、次按钮、图标按钮、渐变按钮）
   - `UgCard`（圆角卡片，支持渐变边框）
   - `UgAvatar`（带在线状态、等级徽章）
   - `UgGradientText`（品牌渐变色文字）
   - `UgBottomNavBar`（5 Tab，自定义图标 + 选中动画）
   - `UgToast`（全局 Toast，Bloc 层可调用）
5. `DioClient`：配置 Base URL、拦截器（Token 附加、错误处理、日志）
6. `AppRouter`（GoRouter）：定义所有路由路径常量，初始仅跳转 Splash → Auth
7. 错误处理基类：`ServerException`、`CacheException`、`ServerFailure`、`CacheFailure`
8. `BlocObserver`：全局 Bloc 日志（开发模式）

**设计 Token（Flutter ThemeData）：**
```dart
class AppColors {
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF7f13ec);
  static const Color secondary = Color(0xFFF97316);
  static const Color secondaryDark = Color(0xFFff6b00);
  static const Color bgDark = Color(0xFF0b0f19);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardSurface = Color(0xFF2D3748);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFad92c9);
  static const Color borderDark = Color(0xFF4d3267);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
}
```

### 7.2 M1 — Auth（预计 3~5 天）

**目标：** 用户可注册、登录、进入 App。

**屏幕：**
- **Sign In**：手机号输入 → 国家码选择（LATAM 优先：MX, CO, AR, CL, PE, BR）→ 下一步
- **Sign Up**：手机号 → OTP 验证码 → 设置用户名/密码（或跳过密码仅用 OTP）→ 进入 App
- **OTP 页**：6 位数字输入框，自动聚焦，倒计时重发

**状态机（Bloc）：**
```
AuthInitial
  → AuthPhoneSubmitted → AuthOtpSent / AuthFailure
  → AuthOtpSubmitted → AuthSuccess / AuthFailure
  → AuthLogoutRequested → AuthInitial
```

**后端（Golang）对应接口：**
- `POST /api/v1/auth/register`
- `POST /api/v1/auth/verify-otp`
- `POST /api/v1/auth/refresh`

**Mock 策略（M1 阶段 Golang 后端未就绪时）：**
- Flutter 层使用 `AuthMockRepository implements AuthRepository`
- 手机号输入任意 10 位数字，OTP 固定为 `123456`
- 登录成功后写入 Hive：`access_token = "mock_token"`, `user = mockUser`

### 7.3 M2 — App Shell（预计 5~7 天）

**目标：** 5 Tab 导航壳完成，各 Tab 主屏可用（Mock 数据）。

**底部导航栏（UgBottomNavBar）：**
- Discover（发现）— 图标：探索/雷达
- Moment（动态）— 图标：闪电/动态
- Live（直播）— 图标：麦克风/直播（中央凸起按钮，带渐变背景）
- Message（消息）— 图标：消息气泡（带未读红点）
- Me（我的）— 图标：个人

**各 Tab 主屏（仅主屏，子页面留占位）：**

| Tab | 主屏内容 | 数据来源 |
|-----|----------|----------|
| Discover | 顶部搜索栏 + 分类标签（Voice Match, Quick Chat, Game）+ 地图缩略/列表 | Mock |
| Moment | 顶部发布入口 + 动态 Feed 列表（图片/语音卡片） | Mock |
| Live | 顶部分类（Party, PK, Gaming）+ 直播间卡片网格 | Mock |
| Message | 顶部 Tab（All, Family, Official）+ 会话列表 | Mock |
| Me | 顶部头像/昵称/等级 + 中间功能网格（Wallet, Store, Level, Settings...）+ 底部设置入口 | Mock |

**路由结构（GoRouter）：**
```dart
/splash
/auth/login
/auth/register
/auth/otp
/home              # ShellRoute，包含 BottomNav
  /discover
  /moment
  /live
  /message
  /profile
```

**状态管理：**
- `ShellBloc`：管理当前选中 Tab、未读消息数红点
- 各 Tab 主屏独立 Bloc：`DiscoverBloc`, `MomentBloc`, `LiveBloc`, `MessageBloc`, `ProfileBloc`

---

## 8. 决策日志（DECISION_LOG）

> 以下决策在本规格撰写前已确定。后续开发中每次重大决策追加到 `docs/DECISION_LOG.md`。

| 时间戳 | 决策 | 选项 | 选择 | 理由 | 决策人 |
|--------|------|------|------|------|--------|
| 2026-06-21 | 开发模式 | A. 全部一次开发 / B. 模块逐个 / C. 后端优先 | **B. 模块逐个** | 用户明确偏好，便于分阶段验收 | 用户 |
| 2026-06-21 | 前端框架 | Flutter / React Native / SwiftUI+Compose | **Flutter** | 跨平台 iOS+Android，一套代码 | 用户 |
| 2026-06-21 | 状态管理 | Riverpod / Bloc / GetX / Provider | **Bloc** | 适合复杂状态机（直播间、聊天），用户选择 | 用户 |
| 2026-06-21 | 后端数据库 | Supabase / Firebase / 自建 PG | **Supabase** | 托管 PostgreSQL + Storage，减少运维 | 用户 |
| 2026-06-21 | 后端语言 | Supabase Edge Functions (JS) / Node.js / Python / Go | **Golang** | 高性能、并发优秀，适合实时房间管理 | 用户 |
| 2026-06-21 | 实时音频 | WebRTC / Agora / UI Mock | **UI Mock（M1~M8）** | 先验证 UX 流程，M9 集成 Agora | 用户 |
| 2026-06-21 | 导航 | Navigator 2.0 / GoRouter / AutoRoute | **GoRouter** | 声明式、支持 Deep Link、与 Bloc 配合好 | 开发团队 |
| 2026-06-21 | 依赖注入 | get_it / injectable / Riverpod | **get_it + injectable** | 编译期代码生成，与 Bloc 生态兼容 | 开发团队 |
| 2026-06-21 | 认证方式 | 邮箱 / 手机号 OTP / 社交登录 | **手机号 OTP** | LATAM 市场手机号普及率高于邮箱 | 开发团队 |

---

## 9. 进度表（PROGRESS）

> 维护于 `docs/PROGRESS.md`。格式如下：

```markdown
| 模块 | 计划开始 | 实际开始 | 计划完成 | 实际完成 | 状态 | 阻塞项 |
|------|----------|----------|----------|----------|------|--------|
| M0 — 基础框架 | 2026-06-23 | — | 2026-06-27 | — | 未开始 | — |
| M1 — Auth | 2026-06-28 | — | 2026-07-02 | — | 未开始 | — |
| M2 — App Shell | 2026-07-03 | — | 2026-07-09 | — | 未开始 | — |
| M3 — Discover | 2026-07-10 | — | 2026-07-23 | — | 未开始 | — |
| M4 — Message | 2026-07-24 | — | 2026-08-06 | — | 未开始 | — |
| M5 — Live | 2026-08-07 | — | 2026-08-20 | — | 未开始 | — |
| M6 — Moment | 2026-08-21 | — | 2026-08-23 | — | 未开始 | — |
| M7 — Profile | 2026-08-24 | — | 2026-09-13 | — | 未开始 | — |
| M8 — 经济与独立模块 | 2026-09-14 | — | 2026-09-20 | — | 未开始 | — |
| M9 — 后端完善+真实音频 | 2026-09-21 | — | 2026-09-30 | — | 未开始 | — |
```

---

## 10. 风险与缓解

| 风险 | 影响 | 缓解措施 |
|------|------|----------|
| 136 屏工作量巨大，可能延期 | 高 | 严格按模块验收；每个模块内按屏幕优先级再细分；UI 占位策略保证始终可演示 |
| Golang + Flutter 并行开发，接口不同步 | 高 | 先写 API 契约文档；Mock Repository 机制让前端不阻塞于后端 |
| Supabase 地理位置查询性能 | 中 | 使用 PostGIS GIST 索引；按城市/国家预分片 |
| WebSocket 连接稳定性（弱网） | 中 | 实现心跳机制、自动重连、消息本地队列 |
| 深色模式设计还原度 | 中 | 每个屏幕开发前对照 `screen.png` 走查；使用截图对比工具 |
| Bloc 样板代码过多 | 低 | 使用 `freezed` + `injectable` 减少手写；共享基类 Bloc |

---

## 11. 下一步行动

1. **用户审查本规格文档** — 确认技术栈、模块划分、Schema 设计
2. **Invoke `writing-plans` skill** — 生成 M0 ~ M2 的详细实施计划
3. **初始化项目仓库** — Flutter 项目 + Golang API 项目 + Docker Compose
4. **开始 M0 开发** — 主题系统、组件库、路由、DI

---

**文档维护：** 本文件由开发团队维护，每次重大变更需更新版本号并追加到 `docs/DECISION_LOG.md`。
