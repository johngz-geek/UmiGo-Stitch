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
