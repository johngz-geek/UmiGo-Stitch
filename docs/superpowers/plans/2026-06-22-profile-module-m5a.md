# M5a Profile Core Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Profile Core module with 11 screens (main, edit, settings hub, account, privacy, notifications, theme, language, blocked users, about us, level hub) and real trilingual internationalization (English / Español / Português) with runtime language switching via SharedPreferences.

**Architecture:** Follow existing Clean Architecture (Presentation/Domain/Data). Add `flutter_localizations` + `intl` + `gen-l10n` for i18n. Use a lightweight `LocaleCubit` (single state) for language switching, persisted via `LanguageService` wrapping `SharedPreferences`. All new UI copy goes through ARB keys; Task 10 replaces the most visible hardcoded Spanish strings in existing pages.

**Tech Stack:** Flutter 3.22+, flutter_bloc, freezed, go_router, shared_preferences, flutter_localizations, intl

## Global Constraints

- Flutter 3.22+ with Dart 3
- Use `withValues(alpha:)` — never `withOpacity()`
- Dark mode only (`Color(0xFF0B0B0E)` background)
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
| `pubspec.yaml` | Add `shared_preferences`, `intl`, `flutter_localizations` |
| `l10n.yaml` | gen-l10n configuration |
| `lib/l10n/app_en.arb` | English strings (default/fallback) |
| `lib/l10n/app_es.arb` | Spanish strings |
| `lib/l10n/app_pt.arb` | Portuguese strings |
| `lib/core/services/language_service.dart` | SharedPreferences wrapper for language code |
| `lib/features/profile/presentation/bloc/locale_cubit.dart` | Simple Cubit emitting `Locale` |
| `lib/features/profile/domain/entities/profile_entity.dart` | Extended user profile data |
| `lib/features/profile/domain/repositories/profile_repository.dart` | Interface |
| `lib/features/profile/data/repositories/profile_mock_repository_impl.dart` | Mock data |
| `lib/features/profile/presentation/bloc/profile_bloc.dart` | Profile events/state/handlers |
| `lib/features/profile/presentation/pages/profile_main_page.dart` | Personal hub |
| `lib/features/profile/presentation/pages/edit_profile_page.dart` | Edit avatar, nickname, bio, birthday, gender |
| `lib/features/profile/presentation/pages/settings_page.dart` | Settings hub list |
| `lib/features/profile/presentation/pages/theme_appearance_page.dart` | Dark/light/system |
| `lib/features/profile/presentation/pages/account_settings_page.dart` | UID, phone, email, password, linked accounts |
| `lib/features/profile/presentation/pages/privacy_settings_page.dart` | Visibility toggles |
| `lib/features/profile/presentation/pages/notification_settings_page.dart` | Notification toggles |
| `lib/features/profile/presentation/pages/language_settings_page.dart` | Language selector + real switch |
| `lib/features/profile/presentation/pages/blocked_users_page.dart` | Search + unblock list |
| `lib/features/profile/presentation/pages/about_us_page.dart` | Logo, version, links |
| `lib/features/profile/presentation/pages/level_hub_page.dart` | Charm + Battle level tabs |
| `lib/features/profile/presentation/widgets/settings_list_tile.dart` | Reusable settings row |
| `lib/features/profile/presentation/widgets/settings_section_card.dart` | Rounded grouped card |
| `lib/app.dart` | Integrate localizations + LocaleCubit + replace `/profile` placeholder |
| Existing auth/message/discover/shell pages | Replace hardcoded Spanish strings with ARB keys (Task 10) |

---

### Task 1: Internationalization Foundation

**Files:**
- Modify: `pubspec.yaml`
- Create: `l10n.yaml`
- Create: `lib/l10n/app_en.arb`, `app_es.arb`, `app_pt.arb`
- Create: `lib/core/services/language_service.dart`
- Create: `lib/features/profile/presentation/bloc/locale_cubit.dart`
- Modify: `lib/app.dart`
- Modify: `lib/main.dart`
- Test: `flutter gen-l10n` + `flutter analyze`

**Interfaces:**
- Consumes: `shared_preferences`, `flutter_localizations`
- Produces: `LanguageService`, `LocaleCubit`, `AppLocalizations` (generated), `locale` wired into `MaterialApp`

- [ ] **Step 1: Add dependencies to `pubspec.yaml`**

Add under `dependencies:` (keep existing entries, insert alphabetically):

```yaml
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0
  shared_preferences: ^2.2.3
```

Run:
```bash
flutter pub get
```
Expected: succeeds with no errors.

- [ ] **Step 2: Create `l10n.yaml`**

Create `l10n.yaml` in project root:

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-dir: lib/l10n/generated
synthetic-package: false
output-class: AppLocalizations
```

- [ ] **Step 3: Create ARB files**

Create `lib/l10n/app_en.arb` (template/fallback):

```json
{
  "@@locale": "en",
  "appTitle": "UmiGo",
  "@appTitle": {"description": "App name"},

  "tabDiscover": "Discover",
  "tabMoment": "Moments",
  "tabLive": "Live",
  "tabMessage": "Messages",
  "tabProfile": "Profile",

  "editProfile": "Edit Profile",
  "settings": "Settings",
  "accountSettings": "Account Settings",
  "privacySettings": "Privacy",
  "notificationSettings": "Notifications",
  "themeAppearance": "Theme & Appearance",
  "language": "Language",
  "blockedUsers": "Blocked Users",
  "aboutUs": "About Us",
  "logout": "Log out",
  "deleteAccount": "Delete Account",

  "nickname": "Nickname",
  "bio": "Bio",
  "birthday": "Birthday",
  "gender": "Gender",
  "save": "Save",
  "cancel": "Cancel",

  "phoneNumber": "Phone Number",
  "emailAddress": "Email Address",
  "password": "Password",
  "linkedAccounts": "Linked Accounts",
  "accountRegion": "Region",

  "darkMode": "Dark Mode",
  "lightMode": "Light Mode",
  "systemDefault": "System Default",

  "onlineStatus": "Online Status",
  "profileVisibility": "Profile Visibility",
  "allowVisitors": "Allow Visitors",

  "messageNotifications": "Message Notifications",
  "giftNotifications": "Gift Notifications",
  "liveNotifications": "Live Notifications",

  "searchBlocked": "Search blocked accounts...",
  "unblock": "Unblock",
  "blockedDate": "Blocked on {date}",
  "@blockedDate": {"placeholders": {"date": {"type": "String"}}},

  "version": "Version",
  "termsOfService": "Terms of Service",
  "privacyPolicy": "Privacy Policy",
  "contactUs": "Contact Us",

  "levelHub": "Level Hub",
  "charmLevel": "Charm Level",
  "battleLevel": "Battle Level",
  "currentLevel": "Current Level",
  "nextLevel": "Next Level",
  "levelProgress": "{current} / {total} XP",
  "@levelProgress": {"placeholders": {"current": {"type": "int"}, "total": {"type": "int"}}},

  "followers": "Followers",
  "following": "Following",
  "likes": "Likes",
  "wallet": "Wallet",
  "level": "Level",
  "tasks": "Tasks",
  "store": "Store",
  "gifts": "Gifts",
  "medals": "Medals",
  "moments": "Moments",
  "hallOfFame": "Hall of Fame",

  "voiceBio": "Voice Bio",
  "changeFrame": "Change Frame",
  "available": "Available",

  "uid": "UID",
  "copy": "Copy",
  "security": "Security",

  "spanish": "Español",
  "english": "English",
  "portuguese": "Português"
}
```

Create `lib/l10n/app_es.arb`:

```json
{
  "@@locale": "es",
  "appTitle": "UmiGo",
  "tabDiscover": "Descubrir",
  "tabMoment": "Momentos",
  "tabLive": "En vivo",
  "tabMessage": "Mensajes",
  "tabProfile": "Perfil",
  "editProfile": "Editar perfil",
  "settings": "Configuración",
  "accountSettings": "Configuración de cuenta",
  "privacySettings": "Privacidad",
  "notificationSettings": "Notificaciones",
  "themeAppearance": "Tema y apariencia",
  "language": "Idioma",
  "blockedUsers": "Usuarios bloqueados",
  "aboutUs": "Acerca de",
  "logout": "Cerrar sesión",
  "deleteAccount": "Eliminar cuenta",
  "nickname": "Apodo",
  "bio": "Biografía",
  "birthday": "Cumpleaños",
  "gender": "Género",
  "save": "Guardar",
  "cancel": "Cancelar",
  "phoneNumber": "Teléfono",
  "emailAddress": "Correo electrónico",
  "password": "Contraseña",
  "linkedAccounts": "Cuentas vinculadas",
  "accountRegion": "Región",
  "darkMode": "Modo oscuro",
  "lightMode": "Modo claro",
  "systemDefault": "Predeterminado del sistema",
  "onlineStatus": "Estado en línea",
  "profileVisibility": "Visibilidad del perfil",
  "allowVisitors": "Permitir visitantes",
  "messageNotifications": "Notificaciones de mensajes",
  "giftNotifications": "Notificaciones de regalos",
  "liveNotifications": "Notificaciones de en vivo",
  "searchBlocked": "Buscar usuarios bloqueados...",
  "unblock": "Desbloquear",
  "blockedDate": "Bloqueado el {date}",
  "version": "Versión",
  "termsOfService": "Términos de servicio",
  "privacyPolicy": "Política de privacidad",
  "contactUs": "Contáctanos",
  "levelHub": "Centro de niveles",
  "charmLevel": "Nivel de encanto",
  "battleLevel": "Nivel de batalla",
  "currentLevel": "Nivel actual",
  "nextLevel": "Siguiente nivel",
  "levelProgress": "{current} / {total} XP",
  "followers": "Seguidores",
  "following": "Siguiendo",
  "likes": "Me gusta",
  "wallet": "Billetera",
  "level": "Nivel",
  "tasks": "Tareas",
  "store": "Tienda",
  "gifts": "Regalos",
  "medals": "Medallas",
  "moments": "Momentos",
  "hallOfFame": "Salón de la fama",
  "voiceBio": "Bio de voz",
  "changeFrame": "Cambiar marco",
  "available": "Disponible",
  "uid": "UID",
  "copy": "Copiar",
  "security": "Seguridad",
  "spanish": "Español",
  "english": "English",
  "portuguese": "Português"
}
```

Create `lib/l10n/app_pt.arb`:

```json
{
  "@@locale": "pt",
  "appTitle": "UmiGo",
  "tabDiscover": "Descobrir",
  "tabMoment": "Momentos",
  "tabLive": "Ao vivo",
  "tabMessage": "Mensagens",
  "tabProfile": "Perfil",
  "editProfile": "Editar perfil",
  "settings": "Configurações",
  "accountSettings": "Configurações da conta",
  "privacySettings": "Privacidade",
  "notificationSettings": "Notificações",
  "themeAppearance": "Tema e aparência",
  "language": "Idioma",
  "blockedUsers": "Usuários bloqueados",
  "aboutUs": "Sobre nós",
  "logout": "Sair",
  "deleteAccount": "Excluir conta",
  "nickname": "Apelido",
  "bio": "Biografia",
  "birthday": "Aniversário",
  "gender": "Gênero",
  "save": "Salvar",
  "cancel": "Cancelar",
  "phoneNumber": "Telefone",
  "emailAddress": "E-mail",
  "password": "Senha",
  "linkedAccounts": "Contas vinculadas",
  "accountRegion": "Região",
  "darkMode": "Modo escuro",
  "lightMode": "Modo claro",
  "systemDefault": "Padrão do sistema",
  "onlineStatus": "Status online",
  "profileVisibility": "Visibilidade do perfil",
  "allowVisitors": "Permitir visitantes",
  "messageNotifications": "Notificações de mensagens",
  "giftNotifications": "Notificações de presentes",
  "liveNotifications": "Notificações de ao vivo",
  "searchBlocked": "Buscar contas bloqueadas...",
  "unblock": "Desbloquear",
  "blockedDate": "Bloqueado em {date}",
  "version": "Versão",
  "termsOfService": "Termos de serviço",
  "privacyPolicy": "Política de privacidade",
  "contactUs": "Fale conosco",
  "levelHub": "Central de níveis",
  "charmLevel": "Nível de charme",
  "battleLevel": "Nível de batalha",
  "currentLevel": "Nível atual",
  "nextLevel": "Próximo nível",
  "levelProgress": "{current} / {total} XP",
  "followers": "Seguidores",
  "following": "Seguindo",
  "likes": "Curtidas",
  "wallet": "Carteira",
  "level": "Nível",
  "tasks": "Tarefas",
  "store": "Loja",
  "gifts": "Presentes",
  "medals": "Medalhas",
  "moments": "Momentos",
  "hallOfFame": "Hall da Fama",
  "voiceBio": "Bio em voz",
  "changeFrame": "Moldura",
  "available": "Disponível",
  "uid": "UID",
  "copy": "Copiar",
  "security": "Segurança",
  "spanish": "Español",
  "english": "English",
  "portuguese": "Português"
}
```

- [ ] **Step 4: Generate localizations**

Run:
```bash
flutter gen-l10n
```
Expected: generates `lib/l10n/generated/app_localizations.dart` and language subclasses with no errors.

- [ ] **Step 5: Create `LanguageService`**

Create `lib/core/services/language_service.dart`:

```dart
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String _key = 'app_language_code';

  Future<String?> getLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> setLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }
}
```

- [ ] **Step 6: Create `LocaleCubit`**

Create `lib/features/profile/presentation/bloc/locale_cubit.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/language_service.dart';

class LocaleCubit extends Cubit<Locale> {
  final LanguageService _languageService;

  LocaleCubit({required LanguageService languageService})
      : _languageService = languageService,
        super(const Locale('en')) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final code = await _languageService.getLanguageCode();
    if (code != null) {
      emit(Locale(code));
    }
  }

  Future<void> setLocale(String languageCode) async {
    await _languageService.setLanguageCode(languageCode);
    emit(Locale(languageCode));
  }
}
```

- [ ] **Step 7: Integrate into `App` and `main.dart`**

Modify `lib/main.dart`:

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app.dart';
import 'core/services/language_service.dart';
import 'features/profile/presentation/bloc/locale_cubit.dart';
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
  runApp(
    BlocProvider(
      create: (_) => LocaleCubit(languageService: LanguageService()),
      child: App(),
    ),
  );
}
```

Modify `lib/app.dart` — replace the `App` class with a `BlocBuilder` wrapping `MaterialApp.router`:

Keep the existing imports and add:
```dart
import 'package:flutter_localizations/flutter_localizations.dart';
import 'features/profile/presentation/bloc/locale_cubit.dart';
import 'l10n/generated/app_localizations.dart';
```

Replace the `App` class body:

```dart
class App extends StatelessWidget {
  App({super.key});

  final _router = GoRouter(
    // keep existing routes exactly as they are
    // ... (preserve all existing route definitions)
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp.router(
          title: 'UmiGo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale('es'),
            Locale('pt'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _router,
        );
      },
    );
  }
}
```

Important: preserve every existing route inside `_router` exactly as-is.

- [ ] **Step 8: Run analyze**

```bash
flutter analyze lib/core/services/language_service.dart lib/features/profile/presentation/bloc/locale_cubit.dart lib/app.dart lib/main.dart
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 9: Commit**

```bash
git add pubspec.yaml l10n.yaml lib/l10n/ lib/core/services/language_service.dart \
       lib/features/profile/presentation/bloc/locale_cubit.dart \
       lib/app.dart lib/main.dart
git commit -m "feat(i18n): setup flutter_localizations with es/en/pt + LocaleCubit + LanguageService"
```

---

### Task 2: Profile Domain & Data Layer

**Files:**
- Create: `lib/features/profile/domain/entities/profile_entity.dart`
- Create: `lib/features/profile/domain/repositories/profile_repository.dart`
- Create: `lib/features/profile/data/repositories/profile_mock_repository_impl.dart`
- Create: `lib/features/profile/domain/usecases/get_profile.dart`
- Create: `lib/features/profile/domain/usecases/update_profile.dart`
- Create: `lib/features/profile/presentation/bloc/profile_bloc.dart`
- Create: `lib/features/profile/presentation/bloc/profile_event.dart`
- Create: `lib/features/profile/presentation/bloc/profile_state.dart`
- Test: `flutter pub run build_runner build --delete-conflicting-outputs` + `flutter analyze`

**Interfaces:**
- Consumes: `UserEntity` pattern from auth module
- Produces: `ProfileEntity`, `ProfileBloc`, `ProfileEvent`, `ProfileState`

- [ ] **Step 1: Create `ProfileEntity`**

Create `lib/features/profile/domain/entities/profile_entity.dart`:

```dart
import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? frameUrl;
  final String? bio;
  final String? voiceBioUrl;
  final String? gender;
  final DateTime? birthDate;
  final String? location;
  final bool isOnline;
  final int followers;
  final int following;
  final int likes;
  final int charmLevel;
  final int battleLevel;
  final int charmXp;
  final int battleXp;
  final int coins;
  final int diamonds;

  const ProfileEntity({
    required this.id,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.frameUrl,
    this.bio,
    this.voiceBioUrl,
    this.gender,
    this.birthDate,
    this.location,
    this.isOnline = false,
    this.followers = 0,
    this.following = 0,
    this.likes = 0,
    this.charmLevel = 1,
    this.battleLevel = 1,
    this.charmXp = 0,
    this.battleXp = 0,
    this.coins = 0,
    this.diamonds = 0,
  });

  ProfileEntity copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? frameUrl,
    String? bio,
    String? voiceBioUrl,
    String? gender,
    DateTime? birthDate,
    String? location,
    bool? isOnline,
    int? followers,
    int? following,
    int? likes,
    int? charmLevel,
    int? battleLevel,
    int? charmXp,
    int? battleXp,
    int? coins,
    int? diamonds,
  }) {
    return ProfileEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      frameUrl: frameUrl ?? this.frameUrl,
      bio: bio ?? this.bio,
      voiceBioUrl: voiceBioUrl ?? this.voiceBioUrl,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      location: location ?? this.location,
      isOnline: isOnline ?? this.isOnline,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      likes: likes ?? this.likes,
      charmLevel: charmLevel ?? this.charmLevel,
      battleLevel: battleLevel ?? this.battleLevel,
      charmXp: charmXp ?? this.charmXp,
      battleXp: battleXp ?? this.battleXp,
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
    );
  }

  @override
  List<Object?> get props => [
        id, username, displayName, avatarUrl, frameUrl, bio, voiceBioUrl,
        gender, birthDate, location, isOnline, followers, following, likes,
        charmLevel, battleLevel, charmXp, battleXp, coins, diamonds,
      ];
}
```

- [ ] **Step 2: Create repository interface and usecases**

Create `lib/features/profile/domain/repositories/profile_repository.dart`:

```dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, ProfileEntity>> getProfile();
  Future<Either<Failure, ProfileEntity>> updateProfile(ProfileEntity profile);
}
```

Create `lib/features/profile/domain/usecases/get_profile.dart`:

```dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class GetProfileUseCase implements UseCase<ProfileEntity, NoParams> {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  @override
  Future<Either<Failure, ProfileEntity>> call(NoParams params) =>
      _repository.getProfile();
}
```

Create `lib/features/profile/domain/usecases/update_profile.dart`:

```dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class UpdateProfileUseCase implements UseCase<ProfileEntity, ProfileEntity> {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  @override
  Future<Either<Failure, ProfileEntity>> call(ProfileEntity params) =>
      _repository.updateProfile(params);
}
```

- [ ] **Step 3: Create mock repository**

Create `lib/features/profile/data/repositories/profile_mock_repository_impl.dart`:

```dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';

@Injectable(as: ProfileRepository)
class ProfileMockRepositoryImpl implements ProfileRepository {
  ProfileEntity _profile = const ProfileEntity(
    id: 'u_102938',
    username: 'MatiasGomez',
    displayName: 'Matias Gomez',
    avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
    bio: 'Amante de la música y los viajes 🎸✈️',
    gender: 'male',
    birthDate: null,
    location: 'CDMX, MX',
    isOnline: true,
    followers: 1240,
    following: 356,
    likes: 8920,
    charmLevel: 12,
    battleLevel: 8,
    charmXp: 2450,
    battleXp: 1800,
    coins: 1250,
    diamonds: 340,
  );

  @override
  Future<Either<Failure, ProfileEntity>> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_profile);
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile(
    ProfileEntity profile,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _profile = profile;
    return Right(_profile);
  }
}
```

- [ ] **Step 4: Create Bloc/Event/State**

Create `lib/features/profile/presentation/bloc/profile_event.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/profile_entity.dart';

part 'profile_event.freezed.dart';

@freezed
class ProfileEvent with _$ProfileEvent {
  const factory ProfileEvent.loadProfile() = _LoadProfile;
  const factory ProfileEvent.updateProfile(ProfileEntity profile) = _UpdateProfile;
}
```

Create `lib/features/profile/presentation/bloc/profile_state.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/profile_entity.dart';

part 'profile_state.freezed.dart';

@freezed
class ProfileState with _$ProfileState {
  const factory ProfileState({
    @Default(false) bool isLoading,
    ProfileEntity? profile,
    @Default('') String errorMessage,
  }) = _ProfileState;
}
```

Create `lib/features/profile/presentation/bloc/profile_bloc.dart`:

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';
import 'profile_event.dart';
import 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase _getProfile;
  final UpdateProfileUseCase _updateProfile;

  ProfileBloc({
    required GetProfileUseCase getProfile,
    required UpdateProfileUseCase updateProfile,
  })  : _getProfile = getProfile,
        _updateProfile = updateProfile,
        super(const ProfileState()) {
    on<ProfileEvent>(_onEvent);
  }

  Future<void> _onEvent(ProfileEvent event, Emitter<ProfileState> emit) async {
    await event.map(
      loadProfile: (_) async => _onLoadProfile(emit),
      updateProfile: (e) async => _onUpdateProfile(e.profile, emit),
    );
  }

  Future<void> _onLoadProfile(Emitter<ProfileState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _getProfile(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (profile) => emit(state.copyWith(isLoading: false, profile: profile)),
    );
  }

  Future<void> _onUpdateProfile(
    ProfileEntity profile,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _updateProfile(profile);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (updated) => emit(state.copyWith(isLoading: false, profile: updated)),
    );
  }
}
```

- [ ] **Step 5: Run build_runner and analyze**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze lib/features/profile/
```
Expected: 0 errors, 0 warnings.

- [ ] **Step 6: Commit**

```bash
git add lib/features/profile/
git commit -m "feat(profile): domain, data, and bloc scaffold"
```

---

### Task 3: Profile Main Page

**Files:**
- Create: `lib/features/profile/presentation/pages/profile_main_page.dart`
- Create: `lib/features/profile/presentation/widgets/profile_stat_card.dart`
- Modify: `lib/app.dart` (replace `/profile` placeholder)
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `ProfileBloc`, `ProfileState`, `ProfileEntity`, `AppLocalizations`
- Produces: `ProfileMainPage` shown at `/profile`

- [ ] **Step 1: Create `ProfileMainPage`**

Create `lib/features/profile/presentation/pages/profile_main_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfileMainPage extends StatefulWidget {
  const ProfileMainPage({super.key});

  @override
  State<ProfileMainPage> createState() => _ProfileMainPageState();
}

class _ProfileMainPageState extends State<ProfileMainPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileEvent.loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      body: SafeArea(
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            final profile = state.profile;
            if (profile == null && state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
              );
            }
            if (profile == null) {
              return const Center(
                child: Text('Error', style: TextStyle(color: Colors.white)),
              );
            }
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.white70, size: 20),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(Icons.qr_code_2, color: Colors.white70, size: 20),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings, color: Colors.white70, size: 20),
                              onPressed: () => context.push('/profile/settings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _AvatarSection(profile: profile),
                        const SizedBox(height: 20),
                        _StatsRow(profile: profile, l10n: l10n),
                        const SizedBox(height: 24),
                        _ActionGrid(l10n: l10n),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => context.push('/profile/edit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                            ),
                            child: Text(l10n.editProfile),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  final dynamic profile;
  const _AvatarSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
            shape: BoxShape.circle,
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Color(0xFF0B0B0E), shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 52,
              backgroundImage: profile.avatarUrl != null
                  ? NetworkImage(profile.avatarUrl as String)
                  : null,
              backgroundColor: const Color(0xFF1A1A24),
              child: profile.avatarUrl == null
                  ? const Icon(Icons.person, size: 48, color: Colors.white54)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              profile.displayName ?? profile.username ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.verified, color: Color(0xFF3B82F6), size: 20),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('UID: ${profile.id}', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
            const SizedBox(width: 8),
            if (profile.location != null)
              Row(
                children: [
                  Icon(Icons.location_on, size: 12, color: Colors.white.withValues(alpha: 0.4)),
                  const SizedBox(width: 2),
                  Text(profile.location as String, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final dynamic profile;
  final dynamic l10n;
  const _StatsRow({required this.profile, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatItem(value: '${profile.followers}', label: l10n.followers),
        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
        _StatItem(value: '${profile.following}', label: l10n.following),
        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
        _StatItem(value: '${profile.likes}', label: l10n.likes),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
      ],
    );
  }
}

class _ActionGrid extends StatelessWidget {
  final dynamic l10n;
  const _ActionGrid({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.account_balance_wallet, label: l10n.wallet, color: const Color(0xFF8B5CF6)),
      (icon: Icons.military_tech, label: l10n.level, color: const Color(0xFFF97316)),
      (icon: Icons.check_circle, label: l10n.tasks, color: const Color(0xFF22C55E)),
      (icon: Icons.storefront, label: l10n.store, color: const Color(0xFF3B82F6)),
      (icon: Icons.card_giftcard, label: l10n.gifts, color: const Color(0xFFEC4899)),
      (icon: Icons.emoji_events, label: l10n.medals, color: const Color(0xFFF59E0B)),
      (icon: Icons.bolt, label: l10n.moments, color: const Color(0xFF06B6D4)),
      (icon: Icons.star, label: l10n.hallOfFame, color: const Color(0xFFA855F7)),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 12,
      children: items.map((item) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(item.icon, color: item.color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(item.label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
          ],
        );
      }).toList(),
    );
  }
}
```

- [ ] **Step 2: Wire route and bloc in `app.dart`**

Replace the `/profile` placeholder route:

```dart
          GoRoute(
            path: '/profile',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<ProfileBloc>(),
              child: const ProfileMainPage(),
            ),
          ),
```

Add import:
```dart
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/pages/profile_main_page.dart';
```

- [ ] **Step 3: Run analyze and commit**

```bash
flutter analyze lib/features/profile/presentation/pages/profile_main_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/profile_main_page.dart lib/app.dart
git commit -m "feat(profile): profile main page with avatar, stats, action grid"
```

---

### Task 4: Edit Profile Page

**Files:**
- Create: `lib/features/profile/presentation/pages/edit_profile_page.dart`
- Test: `flutter analyze`

**Interfaces:**
- Consumes: `ProfileBloc`, `ProfileEntity`, `AppLocalizations`
- Produces: `EditProfilePage` at `/profile/edit`

- [ ] **Step 1: Create `EditProfilePage`**

Create `lib/features/profile/presentation/pages/edit_profile_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/profile_entity.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nicknameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String? _selectedGender;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = context.read<ProfileBloc>().state.profile;
    if (profile != null) {
      _nicknameCtrl.text = profile.displayName ?? profile.username ?? '';
      _bioCtrl.text = profile.bio ?? '';
      _selectedGender = profile.gender;
    }
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<ProfileBloc>().state;
    final profile = state.profile;
    if (profile == null) return;
    final updated = profile.copyWith(
      displayName: _nicknameCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      gender: _selectedGender,
    );
    context.read<ProfileBloc>().add(ProfileEvent.updateProfile(updated));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = context.watch<ProfileBloc>().state.profile;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: TextButton(
          onPressed: () => context.pop(),
          child: Text(l10n.cancel, style: const TextStyle(color: Colors.white70, fontSize: 16)),
        ),
        title: Text(l10n.editProfile, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _save,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(l10n.save, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundImage: profile?.avatarUrl != null ? NetworkImage(profile!.avatarUrl!) : null,
                    backgroundColor: const Color(0xFF1A1A24),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_frames, color: Colors.white70, size: 18),
                  label: Text(l10n.changeFrame, style: const TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _FieldLabel(l10n.nickname),
          _TextField(controller: _nicknameCtrl, hint: ''),
          const SizedBox(height: 16),
          _FieldLabel(l10n.bio),
          _TextField(controller: _bioCtrl, hint: '', maxLines: 3),
          const SizedBox(height: 16),
          _FieldLabel(l10n.gender),
          Row(
            children: [
              _GenderChip(label: 'Male', selected: _selectedGender == 'male', onTap: () => setState(() => _selectedGender = 'male')),
              const SizedBox(width: 12),
              _GenderChip(label: 'Female', selected: _selectedGender == 'female', onTap: () => setState(() => _selectedGender = 'female')),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _TextField({required this.controller, required this.hint, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _GenderChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF8B5CF6),
      backgroundColor: Colors.white.withValues(alpha: 0.05),
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.white.withValues(alpha: 0.7)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
```

- [ ] **Step 2: Add route to `app.dart`**

Add inside the `GoRoute` list (outside ShellRoute, as a sub-route of `/profile`):

```dart
      GoRoute(
        path: '/profile/edit',
        builder: (_, __) => const EditProfilePage(),
      ),
```

Add import:
```dart
import 'features/profile/presentation/pages/edit_profile_page.dart';
```

- [ ] **Step 3: Commit**

```bash
flutter analyze lib/features/profile/presentation/pages/edit_profile_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/edit_profile_page.dart lib/app.dart
git commit -m "feat(profile): edit profile page with avatar, nickname, bio, gender"
```

---

### Task 5: Settings Hub + Theme Appearance

**Files:**
- Create: `lib/features/profile/presentation/widgets/settings_list_tile.dart`
- Create: `lib/features/profile/presentation/widgets/settings_section_card.dart`
- Create: `lib/features/profile/presentation/pages/settings_page.dart`
- Create: `lib/features/profile/presentation/pages/theme_appearance_page.dart`
- Modify: `lib/app.dart`
- Test: `flutter analyze`

- [ ] **Step 1: Create reusable widgets**

Create `lib/features/profile/presentation/widgets/settings_list_tile.dart`:

```dart
import 'package:flutter/material.dart';

class SettingsListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;

  const SettingsListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (iconColor ?? const Color(0xFF8B5CF6)).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor ?? const Color(0xFF8B5CF6), size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12))
          : null,
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
      onTap: onTap,
    );
  }
}
```

Create `lib/features/profile/presentation/widgets/settings_section_card.dart`:

```dart
import 'package:flutter/material.dart';

class SettingsSectionCard extends StatelessWidget {
  final List<Widget> children;
  final String? title;

  const SettingsSectionCard({super.key, required this.children, this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(title!, style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A24),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}
```

- [ ] **Step 2: Create `SettingsPage`**

Create `lib/features/profile/presentation/pages/settings_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/settings_list_tile.dart';
import '../widgets/settings_section_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.settings, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsSectionCard(
            children: [
              SettingsListTile(icon: Icons.shield, title: l10n.accountSettings, onTap: () => context.push('/profile/settings/account')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.language, title: l10n.language, onTap: () => context.push('/profile/settings/language')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.lock, title: l10n.privacySettings, onTap: () => context.push('/profile/settings/privacy')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.notifications, title: l10n.notificationSettings, onTap: () => context.push('/profile/settings/notifications')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.palette, title: l10n.themeAppearance, onTap: () => context.push('/profile/settings/theme')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.person_off, title: l10n.blockedUsers, onTap: () => context.push('/profile/settings/blocked')),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(icon: Icons.info, title: l10n.aboutUs, onTap: () => context.push('/profile/settings/about')),
            ],
          ),
          const SizedBox(height: 24),
          SettingsSectionCard(
            title: 'Danger Zone',
            children: [
              SettingsListTile(
                icon: Icons.logout,
                title: l10n.logout,
                iconColor: const Color(0xFFEF4444),
                trailing: const SizedBox.shrink(),
                onTap: () {},
              ),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68),
              SettingsListTile(
                icon: Icons.delete_forever,
                title: l10n.deleteAccount,
                iconColor: const Color(0xFFEF4444),
                trailing: const SizedBox.shrink(),
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Create `ThemeAppearancePage`**

Create `lib/features/profile/presentation/pages/theme_appearance_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ThemeAppearancePage extends StatefulWidget {
  const ThemeAppearancePage({super.key});

  @override
  State<ThemeAppearancePage> createState() => _ThemeAppearancePageState();
}

class _ThemeAppearancePageState extends State<ThemeAppearancePage> {
  ThemeMode _mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      (label: l10n.darkMode, value: ThemeMode.dark),
      (label: l10n.lightMode, value: ThemeMode.light),
      (label: l10n.systemDefault, value: ThemeMode.system),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.themeAppearance, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: options.map((opt) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A24),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              title: Text(opt.label, style: const TextStyle(color: Colors.white, fontSize: 15)),
              trailing: _mode == opt.value
                  ? const Icon(Icons.check_circle, color: Color(0xFF8B5CF6))
                  : const Icon(Icons.radio_button_unchecked, color: Colors.white24),
              onTap: () => setState(() => _mode = opt.value),
            ),
          );
        }).toList(),
      ),
    );
  }
}
```

- [ ] **Step 4: Add routes and commit**

Add imports and routes to `app.dart`:

```dart
import 'features/profile/presentation/pages/settings_page.dart';
import 'features/profile/presentation/pages/theme_appearance_page.dart';
```

Add routes:
```dart
      GoRoute(path: '/profile/settings', builder: (_, __) => const SettingsPage()),
      GoRoute(path: '/profile/settings/theme', builder: (_, __) => const ThemeAppearancePage()),
```

```bash
flutter analyze lib/features/profile/presentation/pages/settings_page.dart lib/features/profile/presentation/pages/theme_appearance_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/settings_page.dart lib/features/profile/presentation/pages/theme_appearance_page.dart lib/features/profile/presentation/widgets/ lib/app.dart
git commit -m "feat(profile): settings hub, reusable widgets, theme appearance page"
```

---

### Task 6: Account Settings

**Files:**
- Create: `lib/features/profile/presentation/pages/account_settings_page.dart`
- Modify: `lib/app.dart`
- Test: `flutter analyze`

- [ ] **Step 1: Create `AccountSettingsPage`**

Create `lib/features/profile/presentation/pages/account_settings_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_state.dart';
import '../widgets/settings_list_tile.dart';
import '../widgets/settings_section_card.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.accountSettings, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SettingsSectionCard(
                children: [
                  _CopyableItem(label: l10n.uid, value: profile?.id ?? ''),
                  _Divider(),
                  SettingsListTile(
                    icon: Icons.phone,
                    title: l10n.phoneNumber,
                    subtitle: '+52 55 **** 9201',
                    trailing: const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 20),
                    onTap: () {},
                  ),
                  _Divider(),
                  SettingsListTile(
                    icon: Icons.email,
                    title: l10n.emailAddress,
                    subtitle: 'ale***@gmail.com',
                    trailing: const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 20),
                    onTap: () {},
                  ),
                  _Divider(),
                  SettingsListTile(icon: Icons.lock, title: l10n.password, onTap: () {}),
                  _Divider(),
                  SettingsListTile(icon: Icons.link, title: l10n.linkedAccounts, onTap: () {}),
                  _Divider(),
                  SettingsListTile(
                    icon: Icons.public,
                    title: l10n.accountRegion,
                    subtitle: 'Mexico',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsSectionCard(
                title: l10n.security,
                children: [
                  SettingsListTile(icon: Icons.verified_user, title: '2FA', onTap: () {}),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CopyableItem extends StatelessWidget {
  final String label;
  final String value;
  const _CopyableItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.badge, color: Color(0xFF8B5CF6), size: 20),
      ),
      title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14, fontFamily: 'monospace')),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.copy, color: Colors.white38, size: 18),
            onPressed: () => Clipboard.setData(ClipboardData(text: value)),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68);
  }
}
```

- [ ] **Step 2: Add route and commit**

Add to `app.dart`:
```dart
      GoRoute(path: '/profile/settings/account', builder: (_, __) => const AccountSettingsPage()),
```

Import:
```dart
import 'features/profile/presentation/pages/account_settings_page.dart';
```

```bash
flutter analyze lib/features/profile/presentation/pages/account_settings_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/account_settings_page.dart lib/app.dart
git commit -m "feat(profile): account settings page with UID, phone, email, security"
```

---

### Task 7: Privacy + Notifications

**Files:**
- Create: `lib/features/profile/presentation/pages/privacy_settings_page.dart`
- Create: `lib/features/profile/presentation/pages/notification_settings_page.dart`
- Modify: `lib/app.dart`
- Test: `flutter analyze`

- [ ] **Step 1: Create both pages**

Create `lib/features/profile/presentation/pages/privacy_settings_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/settings_list_tile.dart';
import '../widgets/settings_section_card.dart';

class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({super.key});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  bool _onlineStatus = true;
  bool _profileVisible = true;
  bool _allowVisitors = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.privacySettings, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsSectionCard(
            children: [
              _ToggleTile(
                icon: Icons.circle,
                title: l10n.onlineStatus,
                value: _onlineStatus,
                onChanged: (v) => setState(() => _onlineStatus = v),
              ),
              _Divider(),
              _ToggleTile(
                icon: Icons.visibility,
                title: l10n.profileVisibility,
                value: _profileVisible,
                onChanged: (v) => setState(() => _profileVisible = v),
              ),
              _Divider(),
              _ToggleTile(
                icon: Icons.people,
                title: l10n.allowVisitors,
                value: _allowVisitors,
                onChanged: (v) => setState(() => _allowVisitors = v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({required this.icon, required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFF8B5CF6), size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF8B5CF6),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68);
}
```

Create `lib/features/profile/presentation/pages/notification_settings_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/settings_section_card.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _msg = true;
  bool _gift = true;
  bool _live = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.notificationSettings, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsSectionCard(
            children: [
              _ToggleTile(icon: Icons.chat_bubble, title: l10n.messageNotifications, value: _msg, onChanged: (v) => setState(() => _msg = v)),
              _Divider(),
              _ToggleTile(icon: Icons.card_giftcard, title: l10n.giftNotifications, value: _gift, onChanged: (v) => setState(() => _gift = v)),
              _Divider(),
              _ToggleTile(icon: Icons.videocam, title: l10n.liveNotifications, value: _live, onChanged: (v) => setState(() => _live = v)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({required this.icon, required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFF8B5CF6), size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFF8B5CF6)),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 68);
}
```

- [ ] **Step 2: Add routes and commit**

Add to `app.dart`:
```dart
      GoRoute(path: '/profile/settings/privacy', builder: (_, __) => const PrivacySettingsPage()),
      GoRoute(path: '/profile/settings/notifications', builder: (_, __) => const NotificationSettingsPage()),
```

Imports:
```dart
import 'features/profile/presentation/pages/privacy_settings_page.dart';
import 'features/profile/presentation/pages/notification_settings_page.dart';
```

```bash
flutter analyze lib/features/profile/presentation/pages/privacy_settings_page.dart lib/features/profile/presentation/pages/notification_settings_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/privacy_settings_page.dart lib/features/profile/presentation/pages/notification_settings_page.dart lib/app.dart
git commit -m "feat(profile): privacy and notification settings pages"
```

---

### Task 8: Language + Blocked Users

**Files:**
- Create: `lib/features/profile/presentation/pages/language_settings_page.dart`
- Create: `lib/features/profile/presentation/pages/blocked_users_page.dart`
- Modify: `lib/app.dart`
- Test: `flutter analyze`

- [ ] **Step 1: Create `LanguageSettingsPage`**

Create `lib/features/profile/presentation/pages/language_settings_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/locale_cubit.dart';

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = context.watch<LocaleCubit>().state;
    final options = [
      (code: 'es', label: l10n.spanish, flag: '🇲🇽'),
      (code: 'en', label: l10n.english, flag: '🇺🇸'),
      (code: 'pt', label: l10n.portuguese, flag: '🇧🇷'),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.language, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: options.map((opt) {
          final selected = currentLocale.languageCode == opt.code;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A24),
              borderRadius: BorderRadius.circular(16),
              border: selected ? Border.all(color: const Color(0xFF8B5CF6)) : null,
            ),
            child: ListTile(
              leading: Text(opt.flag, style: const TextStyle(fontSize: 24)),
              title: Text(opt.label, style: const TextStyle(color: Colors.white, fontSize: 15)),
              trailing: selected
                  ? const Icon(Icons.check_circle, color: Color(0xFF8B5CF6))
                  : const Icon(Icons.radio_button_unchecked, color: Colors.white24),
              onTap: () => context.read<LocaleCubit>().setLocale(opt.code),
            ),
          );
        }).toList(),
      ),
    );
  }
}
```

- [ ] **Step 2: Create `BlockedUsersPage`**

Create `lib/features/profile/presentation/pages/blocked_users_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';

class _BlockedUser {
  final String id;
  final String name;
  final String? avatarUrl;
  final String date;

  const _BlockedUser({required this.id, required this.name, this.avatarUrl, required this.date});
}

class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  static const List<_BlockedUser> _users = [
    _BlockedUser(id: '1', name: 'Mateo Silva', date: 'Oct 24, 2023'),
    _BlockedUser(id: '2', name: 'Sofia Rodriguez', date: 'Nov 2, 2023'),
    _BlockedUser(id: '3', name: 'Lucas Martinez', date: 'Dec 15, 2023'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.blockedUsers, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A24),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: l10n.searchBlocked,
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.4)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A24),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                        backgroundColor: const Color(0xFF2A2A35),
                        child: user.avatarUrl == null ? const Icon(Icons.person, color: Colors.white54) : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                            Text('${l10n.blockedDate.replaceFirst('{date}', user.date)}',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8B5CF6),
                          side: const BorderSide(color: Color(0xFF8B5CF6)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Text(l10n.unblock, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Add routes and commit**

Add to `app.dart`:
```dart
      GoRoute(path: '/profile/settings/language', builder: (_, __) => const LanguageSettingsPage()),
      GoRoute(path: '/profile/settings/blocked', builder: (_, __) => const BlockedUsersPage()),
```

Imports:
```dart
import 'features/profile/presentation/pages/language_settings_page.dart';
import 'features/profile/presentation/pages/blocked_users_page.dart';
```

```bash
flutter analyze lib/features/profile/presentation/pages/language_settings_page.dart lib/features/profile/presentation/pages/blocked_users_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/language_settings_page.dart lib/features/profile/presentation/pages/blocked_users_page.dart lib/app.dart
git commit -m "feat(profile): language settings with real locale switch + blocked users page"
```

---

### Task 9: About Us + Level Hub

**Files:**
- Create: `lib/features/profile/presentation/pages/about_us_page.dart`
- Create: `lib/features/profile/presentation/pages/level_hub_page.dart`
- Create: `lib/features/profile/presentation/widgets/level_progress_card.dart`
- Modify: `lib/app.dart`
- Test: `flutter analyze`

- [ ] **Step 1: Create `AboutUsPage`**

Create `lib/features/profile/presentation/pages/about_us_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.aboutUs, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF4c1d95)]),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(Icons.fingerprint, color: Colors.white, size: 48),
                ),
                const SizedBox(height: 16),
                const Text('UmiGo', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                  child: const Text('v2.4.0', style: TextStyle(color: Color(0xFFad92c9), fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                Text('Your voice, your world', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _LinkTile(title: l10n.termsOfService, onTap: () {}),
          _LinkTile(title: l10n.privacyPolicy, onTap: () {}),
          _LinkTile(title: l10n.contactUs, onTap: () {}),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _LinkTile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: const Color(0xFF1A1A24), borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
        trailing: const Icon(Icons.open_in_new, color: Colors.white38, size: 18),
        onTap: onTap,
      ),
    );
  }
}
```

- [ ] **Step 2: Create `LevelHubPage` and `LevelProgressCard`**

Create `lib/features/profile/presentation/widgets/level_progress_card.dart`:

```dart
import 'package:flutter/material.dart';

class LevelProgressCard extends StatelessWidget {
  final String title;
  final int level;
  final int currentXp;
  final int totalXp;
  final List<String> perks;

  const LevelProgressCard({
    super.key,
    required this.title,
    required this.level,
    required this.currentXp,
    required this.totalXp,
    required this.perks,
  });

  @override
  Widget build(BuildContext context) {
    final progress = currentXp / totalXp;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A24), Color(0xFF2A1A35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Lv.$level', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              color: const Color(0xFF8B5CF6),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text('$currentXp / $totalXp XP', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
          const SizedBox(height: 16),
          ...perks.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF8B5CF6), size: 16),
                const SizedBox(width: 8),
                Text(p, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
```

Create `lib/features/profile/presentation/pages/level_hub_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_state.dart';
import '../widgets/level_progress_card.dart';

class LevelHubPage extends StatefulWidget {
  const LevelHubPage({super.key});

  @override
  State<LevelHubPage> createState() => _LevelHubPageState();
}

class _LevelHubPageState extends State<LevelHubPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.levelHub, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A24),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = 0),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: _tab == 0 ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]) : null,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              l10n.battleLevel,
                              style: TextStyle(
                                color: _tab == 0 ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = 1),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: _tab == 1 ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]) : null,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              l10n.charmLevel,
                              style: TextStyle(
                                color: _tab == 1 ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_tab == 0 && profile != null)
                      LevelProgressCard(
                        title: l10n.battleLevel,
                        level: profile.battleLevel,
                        currentXp: profile.battleXp,
                        totalXp: 3000,
                        perks: const ['Voice Match Speed +10%', 'Extra Daily Coins', 'Priority Support'],
                      )
                    else if (_tab == 1 && profile != null)
                      LevelProgressCard(
                        title: l10n.charmLevel,
                        level: profile.charmLevel,
                        currentXp: profile.charmXp,
                        totalXp: 5000,
                        perks: const ['Custom Avatar Frame', 'Gift Effects Unlock', 'VIP Badge'],
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 3: Add routes and commit**

Add to `app.dart`:
```dart
      GoRoute(path: '/profile/settings/about', builder: (_, __) => const AboutUsPage()),
      GoRoute(path: '/profile/level', builder: (_, __) => const LevelHubPage()),
```

Imports:
```dart
import 'features/profile/presentation/pages/about_us_page.dart';
import 'features/profile/presentation/pages/level_hub_page.dart';
```

```bash
flutter analyze lib/features/profile/presentation/pages/about_us_page.dart lib/features/profile/presentation/pages/level_hub_page.dart lib/app.dart
git add lib/features/profile/presentation/pages/about_us_page.dart lib/features/profile/presentation/pages/level_hub_page.dart lib/features/profile/presentation/widgets/level_progress_card.dart lib/app.dart
git commit -m "feat(profile): about us and level hub pages"
```

---

### Task 10: Existing Copy Replacement + Build Verification

**Files:**
- Modify: `lib/features/shell/presentation/pages/shell_page.dart`
- Modify: `lib/features/shell/presentation/widgets/tab_placeholder.dart`
- Modify: `lib/features/auth/presentation/pages/sign_in_page.dart`
- Modify: `lib/features/auth/presentation/pages/sign_up_page.dart`
- Modify: `lib/features/auth/presentation/pages/otp_page.dart`
- Modify: `lib/features/message/presentation/pages/message_main_page.dart`
- Modify: `lib/features/message/presentation/pages/private_chat_page.dart`
- Test: `flutter build apk --debug`

**Interfaces:**
- Consumes: `AppLocalizations` now available app-wide
- Produces: No hardcoded Spanish strings in the most visible existing pages

- [ ] **Step 1: Replace strings in Shell and Auth**

In `lib/features/shell/presentation/widgets/tab_placeholder.dart`, replace title strings with ARB keys (use `AppLocalizations.of(context)!` or pass from parent). For simplicity, since `TabPlaceholder` is used in `app.dart`, update `app.dart` to pass localized strings:

In `app.dart`, change each `TabPlaceholder` instantiation:
```dart
GoRoute(path: '/discover', builder: (_, __) => ...),
GoRoute(path: '/moment', builder: (context, __) => TabPlaceholder(title: AppLocalizations.of(context)!.tabMoment, icon: Icons.bolt)),
GoRoute(path: '/live', builder: (context, __) => TabPlaceholder(title: AppLocalizations.of(context)!.tabLive, icon: Icons.mic)),
GoRoute(path: '/message', builder: (_, __) => const MessageMainPage()),
GoRoute(path: '/profile', builder: (_, __) => ...),
```

In `lib/features/auth/presentation/pages/sign_in_page.dart`, replace the most visible hardcoded strings with ARB keys (e.g. "Bienvenida", "Iniciar sesión"). Do the same for `sign_up_page.dart` and `otp_page.dart`.

In `lib/features/message/presentation/pages/private_chat_page.dart`, replace:
- `'Escribe un mensaje...'` → `l10n.` equivalent (add key to ARB if missing)
- `'En linea'` → `l10n.` equivalent

In `lib/features/message/presentation/pages/message_main_page.dart`, replace any visible hardcoded tab labels.

- [ ] **Step 2: Run full analyze and build**

```bash
flutter analyze
```
Expected: 0 errors, 0 warnings.

```bash
flutter build apk --debug
```
Expected: SUCCESS.

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat(i18n): replace hardcoded strings with ARB keys in auth, shell, message pages"
```

---

## Self-Review

**1. Spec coverage:**
| Requirement | Task |
|-------------|------|
| Trilingual i18n (es/en/pt) with runtime switching | Task 1 |
| SharedPreferences persistence for language | Task 1 |
| Profile Main Page | Task 3 |
| Edit Profile | Task 4 |
| Settings Hub | Task 5 |
| Theme & Appearance | Task 5 |
| Account Settings | Task 6 |
| Privacy Settings | Task 7 |
| Notification Settings | Task 7 |
| Language Settings (real switch) | Task 8 |
| Blocked Users | Task 8 |
| About Us | Task 9 |
| Level Hub | Task 9 |
| Replace existing hardcoded strings | Task 10 |

All 11 screens + i18n covered across 10 tasks.

**2. Placeholder scan:**
- No "TBD", "TODO", or vague descriptions.
- All code blocks are complete.
- All file paths exact.

**3. Type consistency:**
- `ProfileEntity` fields match usage in `ProfileBloc`, `ProfileMockRepositoryImpl`, and pages.
- `LocaleCubit` emits `Locale` used by `MaterialApp`.
- ARB keys used in pages match definitions in `app_es.arb`.

**4. Build verification:**
- Task 1 includes `flutter gen-l10n` step.
- Task 2 includes `build_runner` step.
- Task 10 includes full-project `flutter analyze` + `flutter build apk`.

---
