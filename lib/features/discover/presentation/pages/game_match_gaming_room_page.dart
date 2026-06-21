// lib/features/discover/presentation/pages/game_match_gaming_room_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';

class GameMatchGamingRoomPage extends StatefulWidget {
  const GameMatchGamingRoomPage({super.key});

  @override
  State<GameMatchGamingRoomPage> createState() =>
      _GameMatchGamingRoomPageState();
}

class _GameMatchGamingRoomPageState extends State<GameMatchGamingRoomPage> {
  final List<_Player> _players = [
    _Player(name: 'You', isMe: true, isHost: true),
    _Player(name: 'Diego', isReady: true),
    _Player(name: 'Sofia', isReady: true),
    _Player(name: 'Valentina'),
  ];

  bool _isStarting = false;

  void _toggleReady() {
    setState(() {
      _players[0] = _players[0].copyWith(isReady: !_players[0].isReady);
    });
  }

  void _startGame() {
    setState(() => _isStarting = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isStarting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final readyCount = _players.where((p) => p.isReady).length;
    final allReady = readyCount == _players.length;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Ambient glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2563EB).withValues(alpha: 0.12),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                      const Expanded(
                        child: Text(
                          'Game Room',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                // Game selector
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.casino,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Parchis',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Classic dice board game',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          '1.2k playing',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Players section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Players ($readyCount/${_players.length})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: allReady
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          allReady ? 'All Ready' : 'Waiting...',
                          style: TextStyle(
                            color: allReady ? Colors.green[300] : Colors.amber[300],
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Player list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _players.length,
                    itemBuilder: (context, index) {
                      final player = _players[index];
                      return _PlayerCard(
                        player: player,
                        onToggleReady: player.isMe ? _toggleReady : null,
                      );
                    },
                  ),
                ),

                // Bottom action buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _toggleReady,
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              color: _players[0].isReady
                                  ? Colors.green.withValues(alpha: 0.15)
                                  : AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _players[0].isReady
                                    ? Colors.green.withValues(alpha: 0.3)
                                    : Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _players[0].isReady ? 'Ready!' : 'Ready Up',
                                style: TextStyle(
                                  color: _players[0].isReady
                                      ? Colors.green[300]
                                      : Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: allReady ? _startGame : null,
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: allReady ? AppColors.brandGradient : null,
                              color: allReady ? null : AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: allReady
                                  ? null
                                  : Border.all(
                                      color: Colors.white.withValues(alpha: 0.1),
                                    ),
                            ),
                            child: Center(
                              child: _isStarting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      'Start Game',
                                      style: TextStyle(
                                        color: allReady
                                            ? Colors.white
                                            : Colors.white.withValues(alpha: 0.4),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Player {
  final String name;
  final bool isMe;
  final bool isHost;
  final bool isReady;

  _Player({
    required this.name,
    this.isMe = false,
    this.isHost = false,
    this.isReady = false,
  });

  _Player copyWith({bool? isReady}) {
    return _Player(
      name: name,
      isMe: isMe,
      isHost: isHost,
      isReady: isReady ?? this.isReady,
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final _Player player;
  final VoidCallback? onToggleReady;

  const _PlayerCard({required this.player, this.onToggleReady});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: player.isReady
              ? Colors.green.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: player.isReady
                    ? Colors.green.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.1),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: Container(
                color: const Color(0xFF1E293B),
                child: Icon(
                  Icons.person,
                  size: 22,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      player.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (player.isHost) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'HOST',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  player.isReady ? 'Ready to play' : 'Not ready',
                  style: TextStyle(
                    color: player.isReady
                        ? Colors.green[300]
                        : Colors.white.withValues(alpha: 0.4),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Status / Action
          if (player.isMe)
            GestureDetector(
              onTap: onToggleReady,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: player.isReady
                      ? Colors.green.withValues(alpha: 0.15)
                      : AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: player.isReady
                        ? Colors.green.withValues(alpha: 0.3)
                        : AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  player.isReady ? Icons.check : Icons.refresh,
                  color: player.isReady ? Colors.green[300] : AppColors.primary,
                  size: 20,
                ),
              ),
            )
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: player.isReady
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: player.isReady
                      ? Colors.green.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Icon(
                player.isReady ? Icons.check : Icons.hourglass_empty,
                color: player.isReady
                    ? Colors.green[300]
                    : Colors.white.withValues(alpha: 0.3),
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}
