// lib/features/auth/presentation/widgets/otp_input_field.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';

class OtpInputField extends StatelessWidget {
  final List<TextEditingController> controllers;
  final ValueChanged<String>? onCompleted;

  const OtpInputField({super.key, required this.controllers, this.onCompleted});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            controller: controllers[index],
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
              _checkCompletion();
            },
          ),
        );
      }),
    );
  }

  void _checkCompletion() {
    final otp = controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      onCompleted?.call(otp);
    }
  }
}
