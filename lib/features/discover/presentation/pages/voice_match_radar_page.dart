// lib/features/discover/presentation/pages/voice_match_radar_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/discover_bloc.dart';
import '../bloc/discover_event.dart';
import '../bloc/discover_state.dart';
import '../widgets/voice_radar_animation.dart';

class VoiceMatchRadarPage extends StatefulWidget {
  const VoiceMatchRadarPage({super.key});

  @override
  State<VoiceMatchRadarPage> createState() => _VoiceMatchRadarPageState();
}

class _VoiceMatchRadarPageState extends State<VoiceMatchRadarPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    // Auto-start voice match after a short delay to let animation settle
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<DiscoverBloc>().add(const DiscoverEvent.startVoiceMatch());
      }
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DiscoverBloc, DiscoverState>(
      listenWhen: (prev, curr) =>
          prev.voiceMatch == null && curr.voiceMatch != null,
      listener: (_, __) {
        // Navigate to success page when match is found
        context.push('/discover/voice-match/success');
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A1F),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _IconButton(
                      icon: Icons.keyboard_arrow_down,
                      onTap: () => context.pop(),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7566).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFF7566).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF7566),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Live Radar',
                            style: TextStyle(
                              color: Color(0xFFFF7566),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _IconButton(
                      icon: Icons.settings,
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              // Radar
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 360,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const VoiceRadarAnimation(size: 340),

                          // Floating interest tags
                          _FloatingTag(
                            icon: Icons.music_note,
                            label: '#Reggaeton',
                            color: const Color(0xFFFF7566),
                            top: 40,
                            right: 30,
                            floatOffset: 4,
                            floatDelay: 1.0,
                            controller: _floatController,
                          ),
                          _FloatingTag(
                            icon: Icons.sports_esports,
                            label: '#Gaming',
                            color: const Color(0xFFBC9D9A),
                            bottom: 60,
                            left: 20,
                            floatOffset: 5,
                            floatDelay: 0.5,
                            controller: _floatController,
                          ),
                          _FloatingTag(
                            icon: Icons.palette,
                            label: '#Art',
                            color: const Color(0xFFBC9D9A),
                            top: 20,
                            left: 40,
                            floatOffset: 6,
                            floatDelay: 2.0,
                            controller: _floatController,
                          ),
                          _FloatingTag(
                            icon: Icons.movie,
                            label: '#Anime',
                            color: const Color(0xFFBC9D9A),
                            top: 160,
                            right: 0,
                            floatOffset: 7,
                            floatDelay: 0.0,
                            controller: _floatController,
                          ),

                          // Center avatar
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF7566).withValues(alpha: 0.3),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Container(
                                color: const Color(0xFF0A0A1F),
                                child: Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Status text
                    const Text(
                      'Finding your vibe...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Scanning for matching interests nearby...',
                      style: TextStyle(
                        color: const Color(0xFFBC9D9A),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Segmented control
                    Container(
                      width: 280,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Global',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFFBC9D9A),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7566),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF7566).withValues(alpha: 0.25),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Interests',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Edit filters
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        Icons.edit_note,
                        color: const Color(0xFFBC9D9A),
                        size: 18,
                      ),
                      label: Text(
                        'Edit Search Filters',
                        style: TextStyle(
                          color: const Color(0xFFBC9D9A),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _IconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.7),
          size: 22,
        ),
      ),
    );
  }
}

class _FloatingTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double floatOffset;
  final double floatDelay;
  final AnimationController controller;

  const _FloatingTag({
    required this.icon,
    required this.label,
    required this.color,
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.floatOffset,
    required this.floatDelay,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final t = (controller.value + floatDelay / 6) % 1.0;
        final y = sin(t * 2 * pi) * floatOffset;
        return Positioned(
          top: top != null ? top! + y : null,
          bottom: bottom != null ? bottom! - y : null,
          left: left,
          right: right,
          child: child!,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: label.contains('#Reggaeton') ? 0.5 : 0.1),
          ),
          boxShadow: label.contains('#Reggaeton')
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.15),
                    blurRadius: 15,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: label.contains('#Reggaeton') ? Colors.white : color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
