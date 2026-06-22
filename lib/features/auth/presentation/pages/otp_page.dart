// lib/features/auth/presentation/pages/otp_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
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
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  String _otp = '';

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                  Text(l10n.verification, style: AppTextStyles.displayMedium),
                  const SizedBox(height: 8),
                  Text(
                    l10n.enterCodeSentTo('+52 ${widget.phone}'),
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.demoUse,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 48),
                  OtpInputField(
                    controllers: _controllers,
                    onCompleted: (otp) => setState(() => _otp = otp),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: UgButton(
                      text: l10n.verify,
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
                            l10n.resendIn(state.resendSeconds),
                            style: AppTextStyles.bodyMedium,
                          )
                        : TextButton(
                            onPressed: () => context.read<AuthBloc>().add(const AuthEvent.sendOtpPressed()),
                            child: Text(
                              l10n.resendCode,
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
