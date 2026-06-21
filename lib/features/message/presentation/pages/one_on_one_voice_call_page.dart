import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/conversation_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class OneOnOneVoiceCallPage extends StatefulWidget {
  final ConversationEntity conversation;

  const OneOnOneVoiceCallPage({super.key, required this.conversation});

  @override
  State<OneOnOneVoiceCallPage> createState() => _OneOnOneVoiceCallPageState();
}

class _OneOnOneVoiceCallPageState extends State<OneOnOneVoiceCallPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _elapsedSec = 0;
  Timer? _timer;
  bool _isMuted = false;
  bool _isSpeaker = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSec++);
    });
    context.read<MessageBloc>().add(
      MessageEvent.startVoiceCall(widget.conversation.id),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _endCall() {
    context.read<MessageBloc>().add(const MessageEvent.endVoiceCall());
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      body: Stack(
        children: [
          // Ambient background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 0.8,
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 48),
                Text(
                  widget.conversation.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTime(_elapsedSec),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 180 + _pulseController.value * 20,
                      height: 180 + _pulseController.value * 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withValues(
                            alpha: 0.3 - _pulseController.value * 0.2,
                          ),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: CircleAvatar(
                          radius: 72,
                          backgroundColor: const Color(0xFF1A1A24),
                          backgroundImage: widget.conversation.avatarUrl != null
                              ? NetworkImage(widget.conversation.avatarUrl!)
                              : null,
                          child: widget.conversation.avatarUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 64,
                                  color: Colors.white.withValues(alpha: 0.4),
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallControlButton(
                        icon: _isMuted ? Icons.mic_off : Icons.mic,
                        label: _isMuted ? 'Silenciado' : 'Silenciar',
                        isActive: _isMuted,
                        onTap: () => setState(() => _isMuted = !_isMuted),
                      ),
                      _CallControlButton(
                        icon: Icons.call_end,
                        label: 'Colgar',
                        color: const Color(0xFFEF4444),
                        size: 64,
                        onTap: _endCall,
                      ),
                      _CallControlButton(
                        icon: _isSpeaker ? Icons.volume_up : Icons.volume_down,
                        label: 'Altavoz',
                        isActive: _isSpeaker,
                        onTap: () => setState(() => _isSpeaker = !_isSpeaker),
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
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool isActive;
  final double size;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.isActive = false,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color ?? (isActive ? const Color(0xFF8B5CF6) : Colors.white.withValues(alpha: 0.1)),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
