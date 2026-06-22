// lib/features/auth/presentation/pages/sign_up_page.dart
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(child: Text(l10n.signUp)),
    );
  }
}
