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
            title: l10n.dangerZone,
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
