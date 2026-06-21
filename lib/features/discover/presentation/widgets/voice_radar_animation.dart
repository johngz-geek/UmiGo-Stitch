// lib/features/discover/presentation/widgets/voice_radar_animation.dart
import 'dart:math';
import 'package:flutter/material.dart';

class VoiceRadarAnimation extends StatefulWidget {
  final double size;

  const VoiceRadarAnimation({super.key, this.size = 340});

  @override
  State<VoiceRadarAnimation> createState() => _VoiceRadarAnimationState();
}

class _VoiceRadarAnimationState extends State<VoiceRadarAnimation>
    with TickerProviderStateMixin {
  late AnimationController _sweepController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _sweepController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Concentric circles
          _circle(s),
          _circle(s * 0.76),
          _circle(s * 0.53),
          _circle(s * 0.29),

          // Rotating sweep
          AnimatedBuilder(
            animation: _sweepController,
            builder: (_, child) {
              return Transform.rotate(
                angle: _sweepController.value * 2 * pi,
                child: child,
              );
            },
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    const Color(0xFFFF7566).withValues(alpha: 0.05),
                    const Color(0xFFFF7566).withValues(alpha: 0.6),
                  ],
                  stops: const [0.0, 0.65, 0.85, 1.0],
                ),
              ),
            ),
          ),

          // Center avatar glow
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, child) {
              return Container(
                width: 110 + _pulseController.value * 10,
                height: 110 + _pulseController.value * 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF7566).withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _circle(double diameter) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: diameter > 200 ? 0.06 : 0.1),
        ),
      ),
    );
  }
}
