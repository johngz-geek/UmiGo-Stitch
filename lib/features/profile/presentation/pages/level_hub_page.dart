import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_state.dart';
import '../widgets/level_progress_card.dart';

class LevelHubPage extends StatefulWidget {
  const LevelHubPage({super.key});

  @override
  State<LevelHubPage> createState() => _LevelHubPageState();
}

class _LevelHubPageState extends State<LevelHubPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: Text(l10n.levelHub, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A24),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = 0),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: _tab == 0 ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]) : null,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              l10n.battleLevel,
                              style: TextStyle(
                                color: _tab == 0 ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = 1),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: _tab == 1 ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]) : null,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              l10n.charmLevel,
                              style: TextStyle(
                                color: _tab == 1 ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_tab == 0 && profile != null)
                      LevelProgressCard(
                        title: l10n.battleLevel,
                        level: profile.battleLevel,
                        currentXp: profile.battleXp,
                        totalXp: 3000,
                        perks: const ['Voice Match Speed +10%', 'Extra Daily Coins', 'Priority Support'],
                      )
                    else if (_tab == 1 && profile != null)
                      LevelProgressCard(
                        title: l10n.charmLevel,
                        level: profile.charmLevel,
                        currentXp: profile.charmXp,
                        totalXp: 5000,
                        perks: const ['Custom Avatar Frame', 'Gift Effects Unlock', 'VIP Badge'],
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
