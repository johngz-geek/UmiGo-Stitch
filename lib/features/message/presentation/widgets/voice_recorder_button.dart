import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class VoiceRecorderButton extends StatefulWidget {
  final String conversationId;

  const VoiceRecorderButton({super.key, required this.conversationId});

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton> {
  bool _isRecording = false;
  int _durationSec = 0;
  Timer? _timer;
  void _startRecording() {
    setState(() {
      _isRecording = true;
      _durationSec = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _durationSec++);
    });
  }

  void _stopRecording({bool cancel = false}) {
    _timer?.cancel();
    _timer = null;
    final duration = _durationSec;
    setState(() {
      _isRecording = false;
      _durationSec = 0;
    });
    if (!cancel && duration > 0) {
      context.read<MessageBloc>().add(
        MessageEvent.sendMessage(
          conversationId: widget.conversationId,
          content: 'Mensaje de voz',
          type: MessageType.voice,
          voiceDurationSec: duration,
        ),
      );
    }
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressEnd: (_) => _stopRecording(),
      onLongPressMoveUpdate: (details) {
        setState(() {});
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_isRecording)
            Positioned(
              bottom: 60,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(_durationSec),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Desliza para cancelar',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _isRecording ? Colors.red.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isRecording ? Icons.mic : Icons.mic_none,
              color: _isRecording ? Colors.red : Colors.white.withValues(alpha: 0.5),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
