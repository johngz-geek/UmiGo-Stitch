// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'config/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/otp_page.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/discover/domain/entities/room_entity.dart';
import 'features/discover/presentation/bloc/discover_bloc.dart';
import 'features/discover/presentation/pages/discover_main_page.dart';
import 'features/discover/presentation/pages/discover_map_full_page.dart';
import 'features/discover/presentation/pages/game_match_gaming_room_page.dart';
import 'features/discover/presentation/pages/hashtag_popup_page.dart';
import 'features/discover/presentation/pages/hashtag_search_results_page.dart';
import 'features/discover/presentation/pages/live_now_party_room_page.dart';
import 'features/discover/presentation/pages/live_now_popup_page.dart';
import 'features/discover/presentation/pages/location_chat_page.dart';
import 'features/discover/presentation/pages/quick_chat_conversation_page.dart';
import 'features/discover/presentation/pages/quick_chat_end_page.dart';
import 'features/discover/presentation/pages/quick_chat_list_page.dart';
import 'features/discover/presentation/pages/quick_chat_match_success_page.dart';
import 'features/discover/presentation/pages/trending_popup_page.dart';
import 'features/discover/presentation/pages/voice_call_icebreaker_page.dart';
import 'features/discover/presentation/pages/voice_call_summary_page.dart';
import 'features/discover/presentation/pages/voice_match_radar_page.dart';
import 'features/discover/presentation/pages/voice_match_success_page.dart';
import 'features/message/domain/entities/conversation_entity.dart';
import 'features/message/presentation/bloc/message_bloc.dart';
import 'features/message/presentation/pages/message_main_page.dart';
import 'features/message/presentation/pages/family_chat_page.dart';
import 'features/message/presentation/pages/family_voice_lounge_page.dart';
import 'features/message/presentation/pages/global_chat_page.dart';
import 'features/message/presentation/pages/official_event_detail_page.dart';
import 'features/message/presentation/pages/official_messages_page.dart';
import 'features/message/presentation/pages/private_chat_first_contact_page.dart';
import 'features/message/presentation/pages/one_on_one_voice_call_page.dart';
import 'features/message/presentation/pages/private_chat_page.dart';
import 'features/profile/presentation/bloc/locale_cubit.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/bloc/tasks_bloc.dart';
import 'features/profile/presentation/bloc/wallet_bloc.dart';
import 'features/profile/presentation/pages/edit_profile_page.dart';
import 'features/profile/presentation/pages/profile_main_page.dart';
import 'features/profile/presentation/pages/settings_page.dart';
import 'features/profile/presentation/pages/account_settings_page.dart';
import 'features/profile/presentation/pages/theme_appearance_page.dart';
import 'features/profile/presentation/pages/privacy_settings_page.dart';
import 'features/profile/presentation/pages/notification_settings_page.dart';
import 'features/profile/presentation/pages/language_settings_page.dart';
import 'features/profile/presentation/pages/blocked_users_page.dart';
import 'features/profile/presentation/pages/about_us_page.dart';
import 'features/profile/presentation/pages/level_hub_page.dart';
import 'features/profile/presentation/pages/wallet_page.dart';
import 'features/profile/presentation/pages/withdrawal_page.dart';
import 'features/profile/presentation/pages/gifts_page.dart';
import 'features/profile/presentation/pages/medals_page.dart';
import 'features/profile/presentation/pages/hall_of_fame_page.dart';
import 'features/profile/presentation/pages/tasks_page.dart';
import 'features/profile/presentation/pages/profile_moments_page.dart';
import 'features/profile/presentation/pages/visitor_log_page.dart';
import 'features/profile/presentation/pages/voice_match_history_page.dart';
import 'features/shell/presentation/bloc/shell_bloc.dart';
import 'features/shell/presentation/pages/shell_page.dart';
import 'features/shell/presentation/widgets/tab_placeholder.dart';
import 'injection.dart';
import 'l10n/generated/app_localizations.dart';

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
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<ShellBloc>()),
              BlocProvider(create: (_) => getIt<MessageBloc>()),
            ],
            child: ShellPage(child: child),
          );
        },
        routes: [
          GoRoute(
            path: '/discover',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<DiscoverBloc>(),
              child: const DiscoverMainPage(),
            ),
          ),
          GoRoute(path: '/moment', builder: (_, __) => const TabPlaceholder(title: 'Moment', icon: Icons.bolt)),
          GoRoute(path: '/live', builder: (_, __) => const TabPlaceholder(title: 'Live', icon: Icons.mic)),
          GoRoute(
            path: '/message',
            builder: (_, __) => const MessageMainPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<ProfileBloc>(),
              child: const ProfileMainPage(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => BlocProvider<ProfileBloc>(
          create: (_) => getIt<ProfileBloc>(),
          child: const EditProfilePage(),
        ),
      ),
      GoRoute(path: '/profile/settings', builder: (_, __) => const SettingsPage()),
      GoRoute(path: '/profile/settings/theme', builder: (_, __) => const ThemeAppearancePage()),
      GoRoute(path: '/profile/settings/account', builder: (_, __) => const AccountSettingsPage()),
      GoRoute(path: '/profile/settings/privacy', builder: (_, __) => const PrivacySettingsPage()),
      GoRoute(path: '/profile/settings/notifications', builder: (_, __) => const NotificationSettingsPage()),
      GoRoute(path: '/profile/settings/language', builder: (_, __) => const LanguageSettingsPage()),
      GoRoute(path: '/profile/settings/blocked', builder: (_, __) => const BlockedUsersPage()),
      GoRoute(path: '/profile/settings/about', builder: (_, __) => const AboutUsPage()),
      GoRoute(path: '/profile/level', builder: (_, __) => const LevelHubPage()),
      GoRoute(
        path: '/profile/wallet',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<WalletBloc>(),
          child: const WalletPage(),
        ),
      ),
      GoRoute(path: '/profile/wallet/withdrawal', builder: (_, __) => const WithdrawalPage()),
      GoRoute(
        path: '/profile/tasks',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<TasksBloc>(),
          child: const TasksPage(),
        ),
      ),
      GoRoute(path: '/profile/gifts', builder: (_, __) => const GiftsPage()),
      GoRoute(path: '/profile/medals', builder: (_, __) => const MedalsPage()),
      GoRoute(path: '/profile/hall-of-fame', builder: (_, __) => const HallOfFamePage()),
      GoRoute(path: '/profile/moments', builder: (_, __) => const ProfileMomentsPage()),
      GoRoute(path: '/profile/visitors', builder: (_, __) => const VisitorLogPage()),
      GoRoute(path: '/profile/voice-history', builder: (_, __) => const VoiceMatchHistoryPage()),
      GoRoute(
        path: '/discover/map',
        builder: (_, __) => const DiscoverMapFullPage(),
      ),
      GoRoute(
        path: '/discover/voice-match',
        builder: (_, __) => const VoiceMatchRadarPage(),
      ),
      GoRoute(
        path: '/discover/voice-match/success',
        builder: (_, __) => const VoiceMatchSuccessPage(),
      ),
      GoRoute(
        path: '/discover/voice-call',
        builder: (_, __) => const VoiceCallIcebreakerPage(),
      ),
      GoRoute(
        path: '/discover/voice-call/summary',
        builder: (_, __) => const VoiceCallSummaryPage(),
      ),
      GoRoute(
        path: '/discover/quick-chat',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<DiscoverBloc>(),
          child: const QuickChatListPage(),
        ),
      ),
      GoRoute(
        path: '/discover/quick-chat/conversation',
        builder: (context, state) {
          final chat = state.extra as QuickChatEntity?;
          return QuickChatConversationPage(chat: chat);
        },
      ),
      GoRoute(
        path: '/discover/game-room',
        builder: (_, __) => const GameMatchGamingRoomPage(),
      ),
      // M3b: Discover popups and additional screens
      GoRoute(
        path: '/discover/hashtag-popup',
        builder: (_, __) => const HashtagPopupPage(),
      ),
      GoRoute(
        path: '/discover/hashtag-search',
        builder: (_, __) => const HashtagSearchResultsPage(),
      ),
      GoRoute(
        path: '/discover/live-now-popup',
        builder: (_, __) => const LiveNowPopupPage(),
      ),
      GoRoute(
        path: '/discover/party-room',
        builder: (_, __) => const LiveNowPartyRoomPage(),
      ),
      GoRoute(
        path: '/discover/location-chat',
        builder: (_, __) => const LocationChatPage(),
      ),
      GoRoute(
        path: '/discover/trending-popup',
        builder: (_, __) => const TrendingPopupPage(),
      ),
      GoRoute(
        path: '/discover/quick-chat/match-success',
        builder: (_, __) => const QuickChatMatchSuccessPage(),
      ),
      GoRoute(
        path: '/discover/quick-chat/end',
        builder: (_, __) => const QuickChatEndPage(),
      ),
      GoRoute(
        path: '/message/first-contact',
        builder: (context, state) {
          final conv = state.extra as ConversationEntity;
          return PrivateChatFirstContactPage(conversation: conv);
        },
      ),
      GoRoute(
        path: '/message/chat',
        builder: (context, state) {
          final conv = state.extra as ConversationEntity;
          return PrivateChatPage(conversation: conv);
        },
      ),
      GoRoute(
        path: '/message/global-chat',
        builder: (_, __) => const GlobalChatPage(),
      ),
      GoRoute(
        path: '/message/family-chat',
        builder: (_, __) => const FamilyChatPage(),
      ),
      GoRoute(
        path: '/message/family-voice',
        builder: (_, __) => const FamilyVoiceLoungePage(),
      ),
      GoRoute(
        path: '/message/official',
        builder: (_, __) => const OfficialMessagesPage(),
      ),
      GoRoute(
        path: '/message/official/event',
        builder: (_, __) => const OfficialEventDetailPage(),
      ),
      GoRoute(
        path: '/message/private-call',
        builder: (context, state) {
          final conv = state.extra as ConversationEntity;
          return OneOnOneVoiceCallPage(conversation: conv);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthBloc>()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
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
