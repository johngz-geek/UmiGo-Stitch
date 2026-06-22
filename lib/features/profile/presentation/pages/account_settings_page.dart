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
                  SettingsListTile(icon: Icons.verified_user, title: l10n.twoFactorAuth, onTap: () {}),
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
