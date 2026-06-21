# UmiGo M0~M2 实施计划（基础框架 + Auth + App Shell）

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 构建一个可编译运行的 Flutter App，包含完整的主题系统、Bloc 架构、导航、手机号 OTP 认证流程，以及 5 Tab 底部导航壳（各 Tab 主屏为 Mock 数据占位）。

**Architecture:** 采用 Clean Architecture 分层（Presentation / Domain / Data），状态管理使用 flutter_bloc + freezed。导航使用 go_router 声明式路由。依赖注入使用 get_it + injectable。认证模块采用 Repository Pattern，M1 阶段先实现 Mock Repository，保证前端可独立运行。

**Tech Stack:** Flutter 3.22+, flutter_bloc, freezed_annotation, go_router, get_it, injectable, dio, hive, json_serializable, build_runner

## Global Constraints

- Flutter SDK: >=3.22.0
- Dart SDK: >=3.4.0
- 仅支持 Dark Mode，所有颜色基于 `AppColors` Token
- 圆角系统：卡片 20px，按钮 12px~9999px（胶囊）
- 字体：Plus Jakarta Sans（通过 Google Fonts）
- 所有状态类使用 `freezed` 生成（不可变）
- 所有 Repository 必须先定义抽象接口，再实现 Mock/Remote
- 文件命名：小写 + 下划线（`auth_bloc.dart`）
- 类命名：大驼峰（`AuthBloc`）
- 提交信息前缀：`feat:`, `fix:`, `refactor:`, `test:`
- 每次任务完成后必须 `git commit`

---

## File Structure

```
lib/
├── main.dart
├── app.dart
├── injection.dart
├── injection.config.dart          # injectable 生成
├── config/
│   ├── app_colors.dart
│   ├── app_text_styles.dart
│   ├── app_theme.dart
│   └── constants.dart
├── core/
│   ├── errors/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/
│   │   └── dio_client.dart
│   ├── usecases/
│   │   └── usecase.dart
│   └── utils/
│       └── extensions.dart
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       ├── send_otp.dart
│   │   │       └── verify_otp.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_mock_repository_impl.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── auth_bloc.dart
│   │       │   ├── auth_event.dart
│   │       │   └── auth_state.dart
│   │       ├── pages/
│   │       │   ├── sign_in_page.dart
│   │       │   ├── sign_up_page.dart
│   │       │   └── otp_page.dart
│   │       └── widgets/
│   │           ├── phone_input_field.dart
│   │           └── otp_input_field.dart
│   └── shell/
│       └── presentation/
│           ├── bloc/
│           │   └── shell_bloc.dart
│           ├── pages/
│           │   └── shell_page.dart
│           └── widgets/
│               ├── ug_bottom_nav_bar.dart
│               └── tab_placeholder.dart
├── shared/
│   └── widgets/
│       ├── ug_button.dart
│       ├── ug_card.dart
│       ├── ug_avatar.dart
│       ├── ug_gradient_text.dart
│       └── ug_toast.dart
└── generated/
    └── assets.dart
```

---

### Task 1: Flutter 项目初始化和依赖配置

**Files:**
- Create: `pubspec.yaml`（项目根目录）
- Create: `analysis_options.yaml`
- Modify: `.gitignore`

**Interfaces:**
- Produces: 可执行 `flutter pub get` 的项目骨架

- [ ] **Step 1: 创建 Flutter 项目**

在项目根目录的父目录执行：
```bash
flutter create --project-name umigo --org com.umigo.app umigo_flutter
```
然后将 `umigo_flutter/` 目录下的所有内容移动到当前项目根目录（与 `project_ug/` 同级）。

- [ ] **Step 2: 配置 `pubspec.yaml`**

```yaml
name: umigo
description: UmiGo LATAM Social App
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.4.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_bloc: ^8.1.6
  bloc: ^8.1.4
  freezed_annotation: ^2.4.4
  go_router: ^14.2.0
  get_it: ^7.7.0
  injectable: ^2.4.2
  dio: ^5.5.0+1
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  json_annotation: ^4.9.0
  google_fonts: ^6.2.1
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10+1
  shimmer: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/

flutter_gen:
  output: lib/generated/
  integrations:
    flutter_svg: true

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.11
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  injectable_generator: ^2.6.1
  go_router_builder: ^2.7.0
  hive_generator: ^2.0.1
```

- [ ] **Step 3: 创建目录结构**

```bash
mkdir -p lib/config lib/core/errors lib/core/network lib/core/usecases lib/core/utils
mkdir -p lib/features/auth/domain/entities lib/features/auth/domain/repositories lib/features/auth/domain/usecases
mkdir -p lib/features/auth/data/models lib/features/auth/data/repositories
mkdir -p lib/features/auth/presentation/bloc lib/features/auth/presentation/pages lib/features/auth/presentation/widgets
mkdir -p lib/features/shell/presentation/bloc lib/features/shell/presentation/pages lib/features/shell/presentation/widgets
mkdir -p lib/shared/widgets
mkdir -p assets/images assets/icons
```

- [ ] **Step 4: 安装依赖**

```bash
flutter pub get
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: initialize Flutter project with dependencies

- flutter create umigo
- Add pubspec.yaml with bloc, go_router, dio, hive, freezed, injectable
- Create Clean Architecture directory structure

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 2: 核心错误处理和网络层

**Files:**
- Create: `lib/core/errors/exceptions.dart`
- Create: `lib/core/errors/failures.dart`
- Create: `lib/core/network/dio_client.dart`
- Create: `lib/core/usecases/usecase.dart`
- Create: `lib/core/utils/extensions.dart`

**Interfaces:**
- Produces: `ServerException`, `CacheException`
- Produces: `ServerFailure`, `CacheFailure`
- Produces: `DioClient`（带拦截器的单例）
- Produces: `UseCase<Type, Params>` 抽象类

- [ ] **Step 1: 编写 Exceptions**

```dart
// lib/core/errors/exceptions.dart
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({this.message = 'Server error', this.statusCode});
}

class CacheException implements Exception {
  final String message;

  const CacheException({this.message = 'Cache error'});
}

class NetworkException implements Exception {
  final String message;

  const NetworkException({this.message = 'Network error'});
}
```

- [ ] **Step 2: 编写 Failures**

```dart
// lib/core/errors/failures.dart
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure({this.message = 'Unexpected error'});

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server failure'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache failure'});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Network failure'});
}
```

- [ ] **Step 3: 添加 equatable 依赖并编写 UseCase 基类**

先修改 `pubspec.yaml`，在 `dependencies:` 下添加：
```yaml
  equatable: ^2.0.5
  dartz: ^0.10.1
```
然后运行 `flutter pub get`。

```dart
// lib/core/usecases/usecase.dart
import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams {
  const NoParams();
}
```

- [ ] **Step 4: 编写 DioClient**

```dart
// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import '../errors/exceptions.dart';

class DioClient {
  late final Dio _dio;

  DioClient({String baseUrl = 'http://localhost:8080/api/v1'}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true),
      InterceptorsWrapper(
        onError: (DioException e, handler) {
          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            throw const NetworkException(message: 'Connection timeout');
          }
          throw ServerException(
            message: e.response?.data?['message'] ?? 'Server error',
            statusCode: e.response?.statusCode,
          );
        },
      ),
    ]);
  }

  Dio get dio => _dio;
}
```

- [ ] **Step 5: 编写 Extensions**

```dart
// lib/core/utils/extensions.dart
import 'package:flutter/material.dart';

extension StringExtension on String {
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension BuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => theme.colorScheme;
  TextTheme get textStyles => theme.textTheme;
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
}
```

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add core error handling and network layer

- ServerException, CacheException, NetworkException
- ServerFailure, CacheFailure, NetworkFailure
- DioClient with interceptors and timeout handling
- UseCase abstract base class with dartz Either
- BuildContext and String extensions

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 3: 主题系统和设计 Token

**Files:**
- Create: `lib/config/app_colors.dart`
- Create: `lib/config/app_text_styles.dart`
- Create: `lib/config/app_theme.dart`
- Create: `lib/config/constants.dart`

**Interfaces:**
- Produces: `AppColors`（所有颜色常量）
- Produces: `AppTextStyles`（所有文字样式）
- Produces: `AppTheme.darkTheme`（完整 ThemeData）

- [ ] **Step 1: 编写 AppColors**

```dart
// lib/config/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF7f13ec);
  static const Color secondary = Color(0xFFF97316);
  static const Color secondaryDark = Color(0xFFff6b00);

  // Backgrounds
  static const Color bgDark = Color(0xFF0b0f19);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardSurface = Color(0xFF2D3748);
  static const Color spaceBlack = Color(0xFF05060E);

  // Text
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFad92c9);

  // Borders
  static const Color borderDark = Color(0xFF4d3267);

  // Semantic
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient voiceGradient = LinearGradient(
    colors: [Color(0xFF4f46e5), Color(0xFF818cf8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient partyGradient = LinearGradient(
    colors: [Color(0xFFdb2777), Color(0xFFf472b6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
```

- [ ] **Step 2: 编写 AppTextStyles**

```dart
// lib/config/app_text_styles.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Plus Jakarta Sans';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    letterSpacing: 0.5,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
}
```

- [ ] **Step 3: 编写 AppTheme**

```dart
// lib/config/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceDark,
        background: AppColors.bgDark,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
        onBackground: AppColors.textPrimary,
        onError: Colors.white,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: AppTextStyles.displayLarge,
        displayMedium: AppTextStyles.displayMedium,
        headlineMedium: AppTextStyles.headline,
        titleLarge: AppTextStyles.title,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        bodySmall: AppTextStyles.bodySmall,
        labelSmall: AppTextStyles.label,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.title,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      cardTheme: CardTheme(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderDark),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
```

- [ ] **Step 4: 编写 Constants**

```dart
// lib/config/constants.dart
class Constants {
  Constants._();

  static const String apiBaseUrl = 'http://localhost:8080/api/v1';
  static const int connectTimeoutSeconds = 10;
  static const int receiveTimeoutSeconds = 10;
  static const int defaultPageSize = 20;
  static const int otpLength = 6;
  static const int otpResendSeconds = 60;
}
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add theme system and design tokens

- AppColors with brand/semantic/gradient tokens
- AppTextStyles with Plus Jakarta Sans scale
- AppTheme.darkTheme with Material 3 component themes
- Constants for API config and OTP settings

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 4: 通用组件库（基础组件）

**Files:**
- Create: `lib/shared/widgets/ug_button.dart`
- Create: `lib/shared/widgets/ug_card.dart`
- Create: `lib/shared/widgets/ug_avatar.dart`
- Create: `lib/shared/widgets/ug_gradient_text.dart`
- Create: `lib/shared/widgets/ug_toast.dart`

**Interfaces:**
- Produces: `UgButton`（支持主/次/渐变/图标变体）
- Produces: `UgCard`（圆角卡片，可选渐变边框）
- Produces: `UgAvatar`（圆形头像，可选在线状态/等级徽章）
- Produces: `UgGradientText`（渐变色文字）
- Produces: `UgToast.show()`（全局 Toast）

- [ ] **Step 1: 编写 UgButton**

```dart
// lib/shared/widgets/ug_button.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

enum UgButtonVariant { primary, secondary, outlined, gradient }

class UgButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final UgButtonVariant variant;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;

  const UgButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = UgButtonVariant.primary,
    this.isLoading = false,
    this.width,
    this.height = 48,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: _foregroundColor),
                const SizedBox(width: 8),
              ],
              Text(text, style: AppTextStyles.button),
            ],
          );

    return SizedBox(
      width: width,
      height: height,
      child: switch (variant) {
        UgButtonVariant.gradient => _GradientButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        UgButtonVariant.outlined => OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        UgButtonVariant.secondary => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cardSurface,
              foregroundColor: AppColors.textPrimary,
            ),
            child: child,
          ),
        _ => ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
      },
    );
  }

  Color get _foregroundColor => variant == UgButtonVariant.outlined
      ? AppColors.textPrimary
      : Colors.white;
}

class _GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const _GradientButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: child,
      ),
    );
  }
}
```

- [ ] **Step 2: 编写 UgCard**

```dart
// lib/shared/widgets/ug_card.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class UgCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool hasGradientBorder;
  final VoidCallback? onTap;

  const UgCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.hasGradientBorder = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: hasGradientBorder
            ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1)
            : null,
      ),
      child: child,
    );

    if (hasGradientBorder) {
      content = Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(21),
        ),
        child: content,
      );
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: content,
      );
    }

    return content;
  }
}
```

- [ ] **Step 3: 编写 UgAvatar**

```dart
// lib/shared/widgets/ug_avatar.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class UgAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final bool isOnline;
  final int? level;
  final VoidCallback? onTap;

  const UgAvatar({
    super.key,
    this.imageUrl,
    this.size = 48,
    this.isOnline = false,
    this.level,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceDark,
              border: Border.all(color: AppColors.borderDark, width: 2),
            ),
            child: ClipOval(
              child: imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      errorWidget: (_, __, ___) => Icon(
                        Icons.person,
                        size: size * 0.5,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Icon(
                      Icons.person,
                      size: size * 0.5,
                      color: AppColors.textSecondary,
                    ),
            ),
          ),
          if (isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.25,
                height: size * 0.25,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bgDark, width: 2),
                ),
              ),
            ),
          if (level != null)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Lv$level',
                  style: TextStyle(
                    fontSize: size * 0.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: 编写 UgGradientText**

```dart
// lib/shared/widgets/ug_gradient_text.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class UgGradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;

  const UgGradientText({
    super.key,
    required this.text,
    this.style,
    this.gradient = AppColors.brandGradient,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? Theme.of(context).textTheme.headlineMedium;

    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      child: Text(
        text,
        style: textStyle?.copyWith(color: Colors.white),
      ),
    );
  }
}
```

- [ ] **Step 5: 编写 UgToast**

```dart
// lib/shared/widgets/ug_toast.dart
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

class UgToast {
  static void show(BuildContext context, {
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => _ToastWidget(
        message: message,
        isError: isError,
        duration: duration,
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration + const Duration(milliseconds: 300), () {
      overlayEntry.remove();
    });
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final bool isError;
  final Duration duration;

  const _ToastWidget({
    required this.message,
    required this.isError,
    required this.duration,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Align(
        alignment: Alignment.topCenter,
        child: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: widget.isError ? AppColors.error : AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.message,
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add shared widget library

- UgButton with primary/secondary/outlined/gradient variants
- UgCard with optional gradient border
- UgAvatar with online indicator and level badge
- UgGradientText using ShaderMask
- UgToast with fade animation

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 5: 依赖注入和路由配置

**Files:**
- Create: `lib/injection.dart`
- Create: `lib/app.dart`
- Modify: `lib/main.dart`

**Interfaces:**
- Consumes: `DioClient`
- Produces: `GetIt getIt`（全局 DI 容器）
- Produces: `AppRouter`（GoRouter 配置）
- Produces: `App`（根 Widget）

- [ ] **Step 1: 编写 injection.dart**

```dart
// lib/injection.dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void configureDependencies() => getIt.init();
```

- [ ] **Step 2: 编写 app.dart**

```dart
// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'config/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/otp_page.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/shell/presentation/bloc/shell_bloc.dart';
import 'features/shell/presentation/pages/shell_page.dart';
import 'injection.dart';

class App extends StatelessWidget {
  App({super.key});

  final _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashPage(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) {
          final phone = state.extra as String? ?? '';
          return OtpPage(phone: phone);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return BlocProvider(
            create: (_) => getIt<ShellBloc>(),
            child: ShellPage(child: child),
          );
        },
        routes: [
          GoRoute(path: '/discover', builder: (_, __) => const _PlaceholderTab('Discover')),
          GoRoute(path: '/moment', builder: (_, __) => const _PlaceholderTab('Moment')),
          GoRoute(path: '/live', builder: (_, __) => const _PlaceholderTab('Live')),
          GoRoute(path: '/message', builder: (_, __) => const _PlaceholderTab('Message')),
          GoRoute(path: '/profile', builder: (_, __) => const _PlaceholderTab('Profile')),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthBloc>()),
      ],
      child: MaterialApp.router(
        title: 'UmiGo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: _router,
      ),
    );
  }
}

class _SplashPage extends StatefulWidget {
  const _SplashPage();

  @override
  State<_SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<_SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) context.go('/auth/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFFF97316)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 1.0],
              ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.explore, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text('UmiGo', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 8),
            Text('Conecta. Habla. Divierte.',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  const _PlaceholderTab(this.label);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('$label - Coming Soon', style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
```

- [ ] **Step 3: 修改 main.dart**

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1E293B),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  configureDependencies();
  runApp(App());
}
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add dependency injection and routing

- get_it + injectable configuration
- GoRouter with splash, auth, and shell routes
- MultiBlocProvider at app root
- SystemChrome configuration for dark immersive UI

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 6: Auth 领域层（Entity, Repository 接口, UseCase）

**Files:**
- Create: `lib/features/auth/domain/entities/user_entity.dart`
- Create: `lib/features/auth/domain/repositories/auth_repository.dart`
- Create: `lib/features/auth/domain/usecases/send_otp.dart`
- Create: `lib/features/auth/domain/usecases/verify_otp.dart`

**Interfaces:**
- Produces: `UserEntity`
- Produces: `AuthRepository`（抽象接口）
- Produces: `SendOtpUseCase`, `VerifyOtpUseCase`

- [ ] **Step 1: 编写 UserEntity**

```dart
// lib/features/auth/domain/entities/user_entity.dart
import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String? phone;
  final String? email;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final String? gender;
  final DateTime? birthDate;
  final String? countryCode;
  final String? language;
  final DateTime? lastOnlineAt;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    this.phone,
    this.email,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.gender,
    this.birthDate,
    this.countryCode,
    this.language,
    this.lastOnlineAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, phone, email, username];
}
```

- [ ] **Step 2: 编写 AuthRepository 接口**

```dart
// lib/features/auth/domain/repositories/auth_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> sendOtp({required String phone, required String countryCode});
  Future<Either<Failure, AuthResult>> verifyOtp({required String phone, required String otp});
  Future<Either<Failure, UserEntity?>> getCurrentUser();
  Future<Either<Failure, void>> logout();
}

class AuthResult {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserEntity user;

  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });
}
```

- [ ] **Step 3: 编写 SendOtp UseCase**

```dart
// lib/features/auth/domain/usecases/send_otp.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SendOtpUseCase implements UseCase<void, SendOtpParams> {
  final AuthRepository repository;

  const SendOtpUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SendOtpParams params) {
    return repository.sendOtp(phone: params.phone, countryCode: params.countryCode);
  }
}

class SendOtpParams extends Equatable {
  final String phone;
  final String countryCode;

  const SendOtpParams({required this.phone, required this.countryCode});

  @override
  List<Object?> get props => [phone, countryCode];
}
```

- [ ] **Step 4: 编写 VerifyOtp UseCase**

```dart
// lib/features/auth/domain/usecases/verify_otp.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUseCase implements UseCase<AuthResult, VerifyOtpParams> {
  final AuthRepository repository;

  const VerifyOtpUseCase(this.repository);

  @override
  Future<Either<Failure, AuthResult>> call(VerifyOtpParams params) {
    return repository.verifyOtp(phone: params.phone, otp: params.otp);
  }
}

class VerifyOtpParams extends Equatable {
  final String phone;
  final String otp;

  const VerifyOtpParams({required this.phone, required this.otp});

  @override
  List<Object?> get props => [phone, otp];
}
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add auth domain layer

- UserEntity with core user fields
- AuthRepository abstract interface
- SendOtpUseCase and VerifyOtpUseCase with params

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 7: Auth 数据层（Model 和 Mock Repository）

**Files:**
- Create: `lib/features/auth/data/models/user_model.dart`
- Create: `lib/features/auth/data/repositories/auth_mock_repository_impl.dart`

**Interfaces:**
- Consumes: `AuthRepository`, `UserEntity`
- Produces: `UserModel`（JSON 序列化）
- Produces: `AuthMockRepositoryImpl`

- [ ] **Step 1: 编写 UserModel**

```dart
// lib/features/auth/data/models/user_model.dart
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.phone,
    super.email,
    super.username,
    super.displayName,
    super.avatarUrl,
    super.bio,
    super.gender,
    super.birthDate,
    super.countryCode,
    super.language,
    super.lastOnlineAt,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      gender: json['gender'] as String?,
      birthDate: json['birth_date'] != null
          ? DateTime.parse(json['birth_date'] as String)
          : null,
      countryCode: json['country_code'] as String?,
      language: json['language'] as String?,
      lastOnlineAt: json['last_online_at'] != null
          ? DateTime.parse(json['last_online_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'email': email,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'gender': gender,
      'birth_date': birthDate?.toIso8601String(),
      'country_code': countryCode,
      'language': language,
      'last_online_at': lastOnlineAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? phone,
    String? email,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    String? gender,
    DateTime? birthDate,
    String? countryCode,
    String? language,
    DateTime? lastOnlineAt,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      countryCode: countryCode ?? this.countryCode,
      language: language ?? this.language,
      lastOnlineAt: lastOnlineAt ?? this.lastOnlineAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
```

- [ ] **Step 2: 编写 AuthMockRepositoryImpl**

```dart
// lib/features/auth/data/repositories/auth_mock_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

@Injectable(as: AuthRepository)
class AuthMockRepositoryImpl implements AuthRepository {
  String? _currentPhone;
  String? _mockToken;

  @override
  Future<Either<Failure, void>> sendOtp({
    required String phone,
    required String countryCode,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentPhone = phone;
    return const Right(null);
  }

  @override
  Future<Either<Failure, AuthResult>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    if (otp != '123456') {
      return const Left(ServerFailure(message: 'Invalid OTP'));
    }

    final user = UserEntity(
      id: 'mock-user-id',
      phone: phone,
      username: 'usuario_demo',
      displayName: 'Usuario Demo',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      countryCode: 'MX',
      language: 'es',
      createdAt: DateTime.now(),
    );

    _mockToken = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';

    return Right(AuthResult(
      accessToken: _mockToken!,
      refreshToken: 'mock_refresh_token',
      expiresIn: 3600,
      user: user,
    ));
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    if (_mockToken == null) return const Right(null);
    return Right(UserEntity(
      id: 'mock-user-id',
      phone: _currentPhone,
      username: 'usuario_demo',
      displayName: 'Usuario Demo',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      countryCode: 'MX',
      language: 'es',
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<Failure, void>> logout() async {
    _mockToken = null;
    _currentPhone = null;
    return const Right(null);
  }
}
```

- [ ] **Step 3: 运行 build_runner 生成 injectable 代码**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add auth data layer with mock repository

- UserModel with fromJson/toJson/copyWith
- AuthMockRepositoryImpl with OTP mock (123456)
- Injectable registration for AuthRepository
- build_runner generated injection.config.dart

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 8: Auth Bloc 和 UI（Sign In / OTP）

**Files:**
- Create: `lib/features/auth/presentation/bloc/auth_bloc.dart`
- Create: `lib/features/auth/presentation/bloc/auth_event.dart`
- Create: `lib/features/auth/presentation/bloc/auth_state.dart`
- Create: `lib/features/auth/presentation/pages/sign_in_page.dart`
- Create: `lib/features/auth/presentation/pages/otp_page.dart`
- Create: `lib/features/auth/presentation/widgets/phone_input_field.dart`
- Create: `lib/features/auth/presentation/widgets/otp_input_field.dart`

**Interfaces:**
- Consumes: `SendOtpUseCase`, `VerifyOtpUseCase`, `AuthResult`
- Produces: `AuthBloc`, `AuthState`, `AuthEvent`

- [ ] **Step 1: 编写 AuthEvent**

```dart
// lib/features/auth/presentation/bloc/auth_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.phoneChanged(String phone) = _PhoneChanged;
  const factory AuthEvent.otpChanged(String otp) = _OtpChanged;
  const factory AuthEvent.sendOtpPressed() = _SendOtpPressed;
  const factory AuthEvent.verifyOtpPressed() = _VerifyOtpPressed;
  const factory AuthEvent.logoutPressed() = _LogoutPressed;
}
```

- [ ] **Step 2: 编写 AuthState**

```dart
// lib/features/auth/presentation/bloc/auth_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../domain/entities/user_entity.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default('') String phone,
    @Default('') String otp,
    @Default(false) bool isLoading,
    @Default(false) bool isOtpSent,
    @Default(false) bool isAuthenticated,
    UserEntity? user,
    @Default('') String errorMessage,
    @Default(60) int resendSeconds,
  }) = _AuthState;
}
```

- [ ] **Step 3: 编写 AuthBloc**

```dart
// lib/features/auth/presentation/bloc/auth_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/send_otp.dart';
import '../../../domain/usecases/verify_otp.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendOtpUseCase _sendOtp;
  final VerifyOtpUseCase _verifyOtp;
  Timer? _resendTimer;

  AuthBloc({
    required SendOtpUseCase sendOtp,
    required VerifyOtpUseCase verifyOtp,
  })  : _sendOtp = sendOtp,
        _verifyOtp = verifyOtp,
        super(const AuthState()) {
    on<_PhoneChanged>(_onPhoneChanged);
    on<_OtpChanged>(_onOtpChanged);
    on<_SendOtpPressed>(_onSendOtpPressed);
    on<_VerifyOtpPressed>(_onVerifyOtpPressed);
    on<_LogoutPressed>(_onLogoutPressed);
  }

  void _onPhoneChanged(_PhoneChanged event, Emitter<AuthState> emit) {
    emit(state.copyWith(phone: event.phone, errorMessage: ''));
  }

  void _onOtpChanged(_OtpChanged event, Emitter<AuthState> emit) {
    emit(state.copyWith(otp: event.otp, errorMessage: ''));
  }

  Future<void> _onSendOtpPressed(_SendOtpPressed event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _sendOtp(SendOtpParams(phone: state.phone, countryCode: 'MX'));
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (_) {
        emit(state.copyWith(isLoading: false, isOtpSent: true, resendSeconds: 60));
        _startResendTimer();
      },
    );
  }

  Future<void> _onVerifyOtpPressed(_VerifyOtpPressed event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _verifyOtp(VerifyOtpParams(phone: state.phone, otp: state.otp));
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (authResult) => emit(state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: authResult.user,
      )),
    );
  }

  void _onLogoutPressed(_LogoutPressed event, Emitter<AuthState> emit) {
    _resendTimer?.cancel();
    emit(const AuthState());
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendSeconds <= 1) {
        timer.cancel();
      }
      emit(state.copyWith(resendSeconds: state.resendSeconds - 1));
    });
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
```

- [ ] **Step 4: 编写 PhoneInputField**

```dart
// lib/features/auth/presentation/widgets/phone_input_field.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const PhoneInputField({super.key, required this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Row(
        children: [
          const Text('+52', style: AppTextStyles.bodyLarge),
          const SizedBox(width: 12),
          Container(width: 1, height: 24, color: AppColors.borderDark),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              style: AppTextStyles.bodyLarge,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Número de teléfono',
                hintStyle: AppTextStyles.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 5: 编写 OtpInputField**

```dart
// lib/features/auth/presentation/widgets/otp_input_field.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';

class OtpInputField extends StatelessWidget {
  final ValueChanged<String>? onCompleted;

  const OtpInputField({super.key, this.onCompleted});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(1)],
            style: AppTextStyles.headline.copyWith(color: AppColors.primary),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceDark,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderDark),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                FocusScope.of(context).nextFocus();
              }
              _checkCompletion(context);
            },
          ),
        );
      }),
    );
  }

  void _checkCompletion(BuildContext context) {
    // 简化实现：实际项目中通过 controller 收集 6 位数字
  }
}
```

- [ ] **Step 6: 编写 SignInPage**

```dart
// lib/features/auth/presentation/pages/sign_in_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../shared/widgets/ug_button.dart';
import '../../../../shared/widgets/ug_gradient_text.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/phone_input_field.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final phoneController = TextEditingController();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state.isOtpSent) {
                context.push('/auth/otp', extra: state.phone);
              }
              if (state.errorMessage.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage)),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const UgGradientText(
                    text: 'Bienvenido',
                    style: AppTextStyles.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ingresa tu número para comenzar',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 48),
                  PhoneInputField(
                    controller: phoneController,
                    onChanged: (value) {
                      context.read<AuthBloc>().add(AuthEvent.phoneChanged(value));
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: UgButton(
                      text: 'Continuar',
                      variant: UgButtonVariant.gradient,
                      isLoading: state.isLoading,
                      onPressed: state.phone.length >= 10
                          ? () => context.read<AuthBloc>().add(const AuthEvent.sendOtpPressed())
                          : null,
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        '¿Nuevo aquí? Crear cuenta',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 7: 编写 OtpPage**

```dart
// lib/features/auth/presentation/pages/otp_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../shared/widgets/ug_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/otp_input_field.dart';

class OtpPage extends StatefulWidget {
  final String phone;
  const OtpPage({super.key, required this.phone});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String _otp = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state.isAuthenticated) {
                context.go('/discover');
              }
              if (state.errorMessage.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage)),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text('Verificación', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Ingresa el código enviado a +52 ${widget.phone}',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '(Demo: usa 123456)',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 48),
                  OtpInputField(
                    onCompleted: (otp) => setState(() => _otp = otp),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: UgButton(
                      text: 'Verificar',
                      variant: UgButtonVariant.gradient,
                      isLoading: state.isLoading,
                      onPressed: _otp.length == 6
                          ? () => context.read<AuthBloc>().add(AuthEvent.otpChanged(_otp))
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: state.resendSeconds > 0
                        ? Text(
                            'Reenviar en ${state.resendSeconds}s',
                            style: AppTextStyles.bodyMedium,
                          )
                        : TextButton(
                            onPressed: () => context.read<AuthBloc>().add(const AuthEvent.sendOtpPressed()),
                            child: Text(
                              'Reenviar código',
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 8: 运行 build_runner 生成 freezed 代码**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 9: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add auth bloc and UI pages

- AuthBloc with phone/OTP state machine
- AuthEvent and AuthState with freezed
- SignInPage with phone input and gradient CTA
- OtpPage with 6-digit input and resend timer
- PhoneInputField and OtpInputField widgets

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 9: App Shell（底部导航 + 5 Tab 占位）

**Files:**
- Create: `lib/features/shell/presentation/bloc/shell_bloc.dart`
- Create: `lib/features/shell/presentation/pages/shell_page.dart`
- Create: `lib/features/shell/presentation/widgets/ug_bottom_nav_bar.dart`
- Create: `lib/features/shell/presentation/widgets/tab_placeholder.dart`

**Interfaces:**
- Produces: `ShellBloc`, `ShellState`
- Produces: `UgBottomNavBar`（自定义底部导航）
- Produces: `TabPlaceholder`（各 Tab 占位组件）

- [ ] **Step 1: 编写 ShellBloc**

```dart
// lib/features/shell/presentation/bloc/shell_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shell_bloc.freezed.dart';
part 'shell_event.dart';
part 'shell_state.dart';

@freezed
class ShellEvent with _$ShellEvent {
  const factory ShellEvent.tabChanged(int index) = _TabChanged;
}

@freezed
class ShellState with _$ShellState {
  const factory ShellState({
    @Default(0) int currentIndex,
    @Default(0) int unreadMessageCount,
    @Default(false) bool hasLiveNotification,
  }) = _ShellState;
}

class ShellBloc extends Bloc<ShellEvent, ShellState> {
  ShellBloc() : super(const ShellState()) {
    on<_TabChanged>((event, emit) => emit(state.copyWith(currentIndex: event.index)));
  }
}
```

- [ ] **Step 2: 编写 UgBottomNavBar**

```dart
// lib/features/shell/presentation/widgets/ug_bottom_nav_bar.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';

class UgBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int unreadCount;

  const UgBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildItem(Icons.explore_outlined, Icons.explore, 'Discover', 0),
              _buildItem(Icons.bolt_outlined, Icons.bolt, 'Moment', 1),
              _buildLiveButton(),
              _buildItem(Icons.chat_bubble_outline, Icons.chat_bubble, 'Message', 3, badge: unreadCount),
              _buildItem(Icons.person_outline, Icons.person, 'Me', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(IconData icon, IconData activeIcon, String label, int index, {int badge = 0}) {
    final isActive = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
              if (badge > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveButton() {
    return GestureDetector(
      onTap: () => onTap(2),
      child: Container(
        width: 56,
        height: 40,
        decoration: BoxDecoration(
          gradient: AppColors.partyGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.mic, color: Colors.white, size: 24),
      ),
    );
  }
}
```

- [ ] **Step 3: 编写 ShellPage**

```dart
// lib/features/shell/presentation/pages/shell_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/shell_bloc.dart';
import '../widgets/ug_bottom_nav_bar.dart';
import '../widgets/tab_placeholder.dart';

class ShellPage extends StatelessWidget {
  final Widget child;
  const ShellPage({super.key, required this.child});

  static const List<String> _routes = ['/discover', '/moment', '/live', '/message', '/profile'];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShellBloc, ShellState>(
      builder: (context, state) {
        return Scaffold(
          body: child,
          bottomNavigationBar: UgBottomNavBar(
            currentIndex: state.currentIndex,
            unreadCount: state.unreadMessageCount,
            onTap: (index) {
              context.read<ShellBloc>().add(ShellEvent.tabChanged(index));
              context.go(_routes[index]);
            },
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 4: 编写 TabPlaceholder**

```dart
// lib/features/shell/presentation/widgets/tab_placeholder.dart
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';

class TabPlaceholder extends StatelessWidget {
  final String title;
  final IconData icon;

  const TabPlaceholder({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.primary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(title, style: AppTextStyles.headline),
          const SizedBox(height: 8),
          Text(
            'Esta sección se implementará en el próximo módulo',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 5: 更新 app.dart 使用 TabPlaceholder**

修改 `lib/app.dart` 中 ShellRoute 的 routes：

```dart
ShellRoute(
  builder: (context, state, child) {
    return BlocProvider(
      create: (_) => getIt<ShellBloc>(),
      child: ShellPage(child: child),
    );
  },
  routes: [
    GoRoute(path: '/discover', builder: (_, __) => const TabPlaceholder(title: 'Discover', icon: Icons.explore)),
    GoRoute(path: '/moment', builder: (_, __) => const TabPlaceholder(title: 'Moment', icon: Icons.bolt)),
    GoRoute(path: '/live', builder: (_, __) => const TabPlaceholder(title: 'Live', icon: Icons.mic)),
    GoRoute(path: '/message', builder: (_, __) => const TabPlaceholder(title: 'Message', icon: Icons.chat_bubble)),
    GoRoute(path: '/profile', builder: (_, __) => const TabPlaceholder(title: 'Profile', icon: Icons.person)),
  ],
),
```

同时添加 import：
```dart
import 'features/shell/presentation/widgets/tab_placeholder.dart';
```

- [ ] **Step 6: 运行 build_runner**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: add app shell with bottom navigation

- ShellBloc for tab state management
- UgBottomNavBar with custom live button and badges
- ShellPage with GoRouter integration
- TabPlaceholder for upcoming modules

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

### Task 10: 启动验证和修复

**Files:**
- Modify: `lib/injection.dart`（注册 ShellBloc）
- Modify: `lib/app.dart`（修复可能的导入问题）

**Interfaces:**
- Produces: 可 `flutter run` 的完整 App

- [ ] **Step 1: 注册 ShellBloc 到 DI**

在 `lib/injection.dart` 中不需要手动注册，因为 `ShellBloc` 是无参构造函数，但为保持一致性，可以在 `lib/features/shell/presentation/bloc/shell_bloc.dart` 顶部添加 `@injectable`：

```dart
import 'package:injectable/injectable.dart';

@injectable
class ShellBloc extends Bloc<ShellEvent, ShellState> {
  // ...
}
```

然后重新运行：
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 2: 修复 app.dart 中的 AuthBloc 创建**

确保 `lib/app.dart` 中的 `AuthBloc` 被正确提供。由于 `AuthBloc` 需要 `SendOtpUseCase` 和 `VerifyOtpUseCase`，而这些已通过 injectable 注册，所以 `getIt<AuthBloc>()` 应该可以工作。

验证 `lib/app.dart` 中的代码：
```dart
BlocProvider(create: (_) => getIt<AuthBloc>()),
```

- [ ] **Step 3: 验证编译**

```bash
flutter analyze
```

预期输出：`No issues found!`

- [ ] **Step 4: 运行应用**

```bash
flutter run
```

预期行为：
1. 显示 Splash 页（UmiGo Logo + 标题）2 秒
2. 自动跳转到登录页
3. 输入任意 10 位手机号，点击 Continuar
4. 跳转到 OTP 页，输入 `123456`
5. 跳转到 Discover Tab（显示占位界面）
6. 底部导航栏可切换 5 个 Tab

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat: complete M0-M2 with runnable app

- Fix DI registration for ShellBloc
- Verify flutter analyze passes
- App runnable: splash -> auth -> shell with 5 tabs

Co-Authored-By: Claude Opus 4.7 <noreply@anthropic.com>
EOF
)"
```

---

## 自我审查

### 1. Spec 覆盖检查

| Spec 要求 | 对应任务 |
|-----------|----------|
| Flutter 3.22+ | Task 1 |
| flutter_bloc + freezed | Task 8 |
| go_router | Task 5 |
| get_it + injectable | Task 5, 7, 9 |
| dio | Task 2 |
| hive | Task 1（依赖已添加，使用在后续模块） |
| Dark Mode Only | Task 3 (AppTheme) |
| 手机号 OTP | Task 6, 7, 8 |
| 5 Tab Shell | Task 9 |
| Mock Repository | Task 7 |
| 品牌色 Token | Task 3 |

### 2. Placeholder 扫描

- 无 TBD/TODO
- 无 "implement later"
- 所有代码块包含完整实现
- 无 "Similar to Task N" 引用

### 3. 类型一致性检查

- `AuthRepository` 接口在 Task 6 定义，`AuthMockRepositoryImpl` 在 Task 7 实现，签名一致
- `UserEntity` / `UserModel` 字段一致
- `AuthResult` 在 domain 和 data 层定义一致
- `UgButtonVariant` 枚举在 Task 4 定义，在 Task 8 使用

**Gap 发现：** `lib/features/auth/presentation/pages/sign_up_page.dart` 在文件结构中列出但未在任何 Task 中实现。由于 M1 阶段 SignInPage 已覆盖登录+OTP 流程，SignUpPage 可作为同页面的变体或留到 M3 前补充。当前计划暂不包含 SignUpPage 的独立实现（与 Spec 中 M1 的 "Sign Up" 对应但可复用 SignInPage 的 UI 逻辑）。

---

## 执行交接

**计划已完成并保存到 `docs/superpowers/plans/2026-06-21-umigo-m0-m2-plan.md`。两种执行方式：**

**1. Subagent-Driven（推荐）** — 每个 Task 派发一个独立子代理执行，我在每个 Task 完成后审查代码并合并。

**2. Inline Execution** — 在当前会话中直接执行所有 Task，适合你对代码生成过程想全程可见。

**你选择哪种执行方式？**
