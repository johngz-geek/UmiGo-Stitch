// lib/features/auth/presentation/pages/sign_in_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;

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
                  UgGradientText(
                    text: l10n.welcome,
                    style: AppTextStyles.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.enterPhoneToStart,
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
                      text: l10n.continueButton,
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
                        l10n.newHereCreateAccount,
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
