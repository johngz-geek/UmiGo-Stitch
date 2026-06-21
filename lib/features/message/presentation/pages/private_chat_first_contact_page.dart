import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class PrivateChatFirstContactPage extends StatelessWidget {
  final ConversationEntity conversation;

  const PrivateChatFirstContactPage({
    super.key,
    required this.conversation,
  });

  static const List<_IcebreakerTopic> _topics = [
    _IcebreakerTopic(emoji: '🎵', label: 'Música', gradient: [Color(0xFF8B5CF6), Color(0xFF6366F1)]),
    _IcebreakerTopic(emoji: '🍕', label: 'Comida', gradient: [Color(0xFFF97316), Color(0xFFFBBF24)]),
    _IcebreakerTopic(emoji: '✈️', label: 'Viajes', gradient: [Color(0xFF06B6D4), Color(0xFF3B82F6)]),
    _IcebreakerTopic(emoji: '🎬', label: 'Películas', gradient: [Color(0xFFEC4899), Color(0xFF8B5CF6)]),
  ];

  void _onTopicSelected(BuildContext context, _IcebreakerTopic topic) {
    final bloc = context.read<MessageBloc>();

    bloc.add(
      MessageEvent.sendMessage(
        conversationId: conversation.id,
        content: '${topic.emoji} ${topic.label}',
        type: MessageType.icebreaker,
      ),
    );

    context.push('/message/chat', extra: conversation);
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
              backgroundImage: conversation.avatarUrl != null
                  ? NetworkImage(conversation.avatarUrl!)
                  : null,
              child: conversation.avatarUrl != null
                  ? null
                  : Icon(
                      Icons.person,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
            ),
            const SizedBox(width: 10),
            Text(
              conversation.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar ring
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.brandGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF0B0B0E),
                    ),
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: const Color(0xFF1A1A24),
                      backgroundImage: conversation.avatarUrl != null
                          ? NetworkImage(conversation.avatarUrl!)
                          : null,
                      child: conversation.avatarUrl != null
                          ? null
                          : Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Headline
              Text(
                'Primera vez charlando con ${conversation.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Elige un tema para romper el hielo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 40),

              // Topic cards grid
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: _topics.map((topic) {
                  return _TopicCard(
                    topic: topic,
                    onTap: () => _onTopicSelected(context, topic),
                  );
                }).toList(),
              ),

              const SizedBox(height: 40),

              // Skip text
              GestureDetector(
                onTap: () => context.push('/message/chat', extra: conversation),
                child: Text(
                  'Saltar',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IcebreakerTopic {
  final String emoji;
  final String label;
  final List<Color> gradient;

  const _IcebreakerTopic({
    required this.emoji,
    required this.label,
    required this.gradient,
  });
}

class _TopicCard extends StatelessWidget {
  final _IcebreakerTopic topic;
  final VoidCallback onTap;

  const _TopicCard({required this.topic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: topic.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: topic.gradient.first.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Subtle highlight
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    topic.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    topic.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
