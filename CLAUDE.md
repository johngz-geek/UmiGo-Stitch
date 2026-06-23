# CLAUDE.md

## Project Overview

UmiGo is a LATAM social app built with Flutter. Features: onboarding, voice match radar, live voice rooms, 1-on-1 calls, quick chat, party rooms, family chat, and a coin store. Designed as a phone-mockup app (390×844 dp, dark mode only, Spanish UI).

## Tech Stack

- **Flutter 3.22+ / Dart 3.4+** with Material Design
- **State management:** flutter_bloc + freezed
- **Navigation:** go_router (ShellRoute for bottom tabs)
- **DI:** get_it + injectable (codegen via build_runner)
- **Internationalization:** flutter_localizations + gen-l10n (ARB: en/es/pt, English fallback)
- **HTTP:** dio
- **Code generation:** freezed, json_serializable, injectable_generator

## Architecture

Clean Architecture per feature module:

```
lib/features/<name>/
├── data/          # models, repositories (mock impls)
├── domain/        # entities, usecases, repository interfaces
└── presentation/  # bloc, pages, widgets
```

Shared code: `lib/core/` (network, errors, services), `lib/shared/` (reusable widgets).
Localization: `lib/l10n/` (ARB files + generated code).

## Commands

```bash
flutter pub get            # install dependencies
flutter gen-l10n           # regenerate localization
dart run build_runner build -d  # codegen (freezed, json, injectable)
flutter analyze             # lint check (must be 0 errors, 0 warnings)
timeout 60 flutter analyze  # safe analyze in subagents
```

## Key Conventions

- **Dark mode only**: background `Color(0xFF0B0B0E)`, surface `Color(0xFF1A1A24)`
- **Spanish UI copy** — English and Portuguese also supported via ARB
- **Mock repositories** — no backend integration yet; all data from `*MockRepositoryImpl`
- **`withValues(alpha:)`** replaces deprecated `withOpacity`
- Each feature has its own bloc + freezed events/states
- `flutter analyze` 0 errors/warnings before every commit
- Subagents: no complex bash pipes, no `flutter build apk`
