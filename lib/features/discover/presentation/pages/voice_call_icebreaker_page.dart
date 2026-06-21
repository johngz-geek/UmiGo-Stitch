// lib/features/discover/presentation/pages/voice_call_icebreaker_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VoiceCallIcebreakerPage extends StatefulWidget {
  const VoiceCallIcebreakerPage({super.key});

  @override
  State<VoiceCallIcebreakerPage> createState() => _VoiceCallIcebreakerPageState();
}

class _VoiceCallIcebreakerPageState extends State<VoiceCallIcebreakerPage>
    with TickerProviderStateMixin {
  late AnimationController _visualizerController;

  final List<String> _questions = [
    'What is your most embarrassing Spotify playlist?',
    'If you could have dinner with any fictional character, who would it be?',
    'What\'s the weirdest food you\'ve ever tried?',
    'If you were a superhero, what would your power be?',
  ];
  int _currentQuestionIndex = 0;

  @override
  void initState() {
    super.initState();
    _visualizerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _visualizerController.dispose();
    super.dispose();
  }

  void _nextCard() {
    setState(() {
      _currentQuestionIndex = (_currentQuestionIndex + 1) % _questions.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131315),
      body: Stack(
        children: [
          // Ambient blurred background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.3, -0.3),
                  radius: 0.8,
                  colors: [
                    const Color(0xFF9D2BEE).withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.3, 0.3),
                  radius: 0.8,
                  colors: [
                    const Color(0xFFFF6B4A).withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header: avatars + visualizer
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      // My avatar
                      Stack(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Container(
                                color: const Color(0xFF1E1B21),
                                child: Icon(
                                  Icons.person,
                                  size: 24,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1B21),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              child: Icon(
                                Icons.mic_off,
                                size: 12,
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 12),

                      // Visualizer
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: AnimatedBuilder(
                            animation: _visualizerController,
                            builder: (_, __) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  5,
                                  (i) {
                                    final h = 12 +
                                        sin(_visualizerController.value * pi +
                                                i * 0.8) *
                                            18 +
                                        (i % 2) * 6;
                                    return Container(
                                      width: 3,
                                      height: h.abs().clamp(6, 36),
                                      margin: const EdgeInsets.symmetric(horizontal: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF32B4B4),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Remote avatar
                      Stack(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF32B4B4),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF32B4B4).withValues(alpha: 0.2),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Container(
                                color: const Color(0xFF1E1B21),
                                child: Icon(
                                  Icons.person,
                                  size: 28,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Speaking badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF32B4B4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'SPEAKING',
                    style: TextStyle(
                      color: Color(0xFF131315),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Icebreaker card
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Card
                        AspectRatio(
                          aspectRatio: 4 / 5,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF9D2BEE), Color(0xFFFF6B4A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF9D2BEE).withValues(alpha: 0.25),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Subtle texture overlay
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white.withValues(alpha: 0.03),
                                    ),
                                  ),
                                ),
                                // Blur orb
                                Positioned(
                                  top: -40,
                                  right: -40,
                                  child: Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      // TRUTH badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.1),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.verified,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            SizedBox(width: 5),
                                            Text(
                                              'TRUTH',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const Spacer(),

                                      // Question
                                      Text(
                                        _questions[_currentQuestionIndex],
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          height: 1.3,
                                        ),
                                      ),

                                      const Spacer(),

                                      // Dots + branding
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: List.generate(
                                              3,
                                              (i) => Container(
                                                width: 6,
                                                height: 6,
                                                margin: const EdgeInsets.only(right: 4),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: i == 0
                                                      ? Colors.white
                                                      : Colors.white.withValues(alpha: 0.3),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'UmiGo Icebreaker',
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.5),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Game controls
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: _nextCard,
                                child: Container(
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.15),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.refresh,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Next Card',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: Container(
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.visibility,
                                      color: Color(0xFF9D2BEE),
                                      size: 18,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Reveal Answer',
                                      style: TextStyle(
                                        color: Color(0xFF9D2BEE),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Bottom call controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CallControlButton(
                        icon: Icons.chat_bubble,
                        onTap: () {},
                      ),
                      const SizedBox(width: 16),
                      _CallControlButton(
                        icon: Icons.mic,
                        size: 56,
                        iconSize: 26,
                        backgroundColor: const Color(0xFF131315),
                        borderColor: Colors.white.withValues(alpha: 0.15),
                        onTap: () {},
                      ),
                      const SizedBox(width: 16),
                      _CallControlButton(
                        icon: Icons.call_end,
                        size: 56,
                        iconSize: 26,
                        backgroundColor: Colors.red,
                        iconColor: Colors.white,
                        onTap: () => context.push('/discover/voice-call/summary'),
                      ),
                      const SizedBox(width: 16),
                      _CallControlButton(
                        icon: Icons.volume_up,
                        onTap: () {},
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

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final VoidCallback? onTap;

  const _CallControlButton({
    required this.icon,
    this.size = 44,
    this.iconSize = 20,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white.withValues(alpha: 0.08),
          shape: BoxShape.circle,
          border: borderColor != null
              ? Border.all(color: borderColor!)
              : null,
        ),
        child: Icon(
          icon,
          color: iconColor ?? Colors.white.withValues(alpha: 0.8),
          size: iconSize,
        ),
      ),
    );
  }
}
