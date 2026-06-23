import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_stat_card.dart';

class ProfileMainPage extends StatefulWidget {
  const ProfileMainPage({super.key});

  @override
  State<ProfileMainPage> createState() => _ProfileMainPageState();
}

class _ProfileMainPageState extends State<ProfileMainPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileEvent.loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      body: SafeArea(
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            final profile = state.profile;
            if (profile == null && state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
              );
            }
            if (profile == null) {
              return Center(
                child: Text(l10n.loadError, style: const TextStyle(color: Colors.white)),
              );
            }
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.white70, size: 20),
                              onPressed: () => context.push('/profile/visitors'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.qr_code_2, color: Colors.white70, size: 20),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings, color: Colors.white70, size: 20),
                              onPressed: () => context.push('/profile/settings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _AvatarSection(profile: profile),
                        const SizedBox(height: 20),
                        _StatsRow(profile: profile, l10n: l10n),
                        const SizedBox(height: 24),
                        _ActionGrid(l10n: l10n),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => context.push('/profile/edit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                            ),
                            child: Text(l10n.editProfile),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  final dynamic profile;
  const _AvatarSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
            shape: BoxShape.circle,
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Color(0xFF0B0B0E), shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 52,
              backgroundImage: profile.avatarUrl != null
                  ? NetworkImage(profile.avatarUrl as String)
                  : null,
              backgroundColor: const Color(0xFF1A1A24),
              child: profile.avatarUrl == null
                  ? const Icon(Icons.person, size: 48, color: Colors.white54)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              profile.displayName ?? profile.username ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.verified, color: Color(0xFF3B82F6), size: 20),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('UID: ${profile.id}', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
            const SizedBox(width: 8),
            if (profile.location != null)
              Row(
                children: [
                  Icon(Icons.location_on, size: 12, color: Colors.white.withValues(alpha: 0.4)),
                  const SizedBox(width: 2),
                  Text(profile.location as String, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final dynamic profile;
  final dynamic l10n;
  const _StatsRow({required this.profile, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ProfileStatCard(value: '${profile.followers}', label: l10n.followers),
        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
        ProfileStatCard(value: '${profile.following}', label: l10n.following),
        Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
        ProfileStatCard(value: '${profile.likes}', label: l10n.likes),
      ],
    );
  }
}

class _ActionGrid extends StatelessWidget {
  final dynamic l10n;
  const _ActionGrid({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.account_balance_wallet, label: l10n.wallet, color: const Color(0xFF8B5CF6), route: '/profile/wallet'),
      (icon: Icons.military_tech, label: l10n.level, color: const Color(0xFFF97316), route: '/profile/level'),
      (icon: Icons.check_circle, label: l10n.tasks, color: const Color(0xFF22C55E), route: '/profile/tasks'),
      (icon: Icons.storefront, label: l10n.store, color: const Color(0xFF3B82F6), route: ''),
      (icon: Icons.card_giftcard, label: l10n.gifts, color: const Color(0xFFEC4899), route: '/profile/gifts'),
      (icon: Icons.emoji_events, label: l10n.medals, color: const Color(0xFFF59E0B), route: '/profile/medals'),
      (icon: Icons.bolt, label: l10n.moments, color: const Color(0xFF06B6D4), route: '/profile/moments'),
      (icon: Icons.star, label: l10n.hallOfFame, color: const Color(0xFFA855F7), route: '/profile/hall-of-fame'),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 12,
      children: items.map((item) {
        return GestureDetector(
          onTap: item.route.isNotEmpty ? () => context.push(item.route) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: item.color, size: 24),
              ),
              const SizedBox(height: 6),
              Text(item.label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
