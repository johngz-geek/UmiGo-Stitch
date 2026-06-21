import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';
import '../bloc/message_state.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/gift_shop_panel.dart';
import '../widgets/voice_recorder_button.dart';

class PrivateChatPage extends StatefulWidget {
  final ConversationEntity conversation;
  const PrivateChatPage({super.key, required this.conversation});

  @override
  State<PrivateChatPage> createState() => _PrivateChatPageState();
}

class _PrivateChatPageState extends State<PrivateChatPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<MessageBloc>().add(MessageEvent.loadMessages(widget.conversation.id));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<MessageBloc>().add(
      MessageEvent.sendMessage(
        conversationId: widget.conversation.id,
        content: text,
        type: MessageType.text,
      ),
    );
    _controller.clear();
  }

  void _showImagePicker(BuildContext context) {
    // Implemented in Task 5
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF1A1A24),
              backgroundImage: widget.conversation.avatarUrl != null ? NetworkImage(widget.conversation.avatarUrl!) : null,
              child: widget.conversation.avatarUrl != null
                  ? null
                  : Icon(Icons.person, size: 18, color: Colors.white.withValues(alpha: 0.5)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.conversation.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                if (widget.conversation.isOnline)
                  const Text('En linea', style: TextStyle(color: Color(0xFF4ADE80), fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<MessageBloc, MessageState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final msg = state.messages[index];
                    return ChatBubble(message: msg, isMe: msg.senderId == 'currentUser');
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B0B0E),
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.sentiment_satisfied, color: Colors.white.withValues(alpha: 0.5)),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(Icons.image, color: Colors.white.withValues(alpha: 0.5)),
                    onPressed: () => _showImagePicker(context),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.redeem, color: Color(0xFF8B5CF6)),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => GiftShopPanel(
                          conversationId: widget.conversation.id,
                        ),
                      );
                    },
                  ),
                  VoiceRecorderButton(conversationId: widget.conversation.id),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFF97316)]),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
