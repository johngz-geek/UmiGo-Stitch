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
import 'features/shell/presentation/widgets/tab_placeholder.dart';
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
          GoRoute(path: '/discover', builder: (_, __) => const TabPlaceholder(title: 'Discover', icon: Icons.explore)),
          GoRoute(path: '/moment', builder: (_, __) => const TabPlaceholder(title: 'Moment', icon: Icons.bolt)),
          GoRoute(path: '/live', builder: (_, __) => const TabPlaceholder(title: 'Live', icon: Icons.mic)),
          GoRoute(path: '/message', builder: (_, __) => const TabPlaceholder(title: 'Message', icon: Icons.chat_bubble)),
          GoRoute(path: '/profile', builder: (_, __) => const TabPlaceholder(title: 'Profile', icon: Icons.person)),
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
