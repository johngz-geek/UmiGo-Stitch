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
