import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/message_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';

class _GiftItem {
  final String emoji;
  final String name;
  final int coins;

  const _GiftItem({required this.emoji, required this.name, required this.coins});
}

class GiftShopPanel extends StatelessWidget {
  final String conversationId;

  const GiftShopPanel({super.key, required this.conversationId});

  static const List<_GiftItem> _gifts = [
    _GiftItem(emoji: '🌹', name: 'Rosa', coins: 10),
    _GiftItem(emoji: '🧸', name: 'Osito', coins: 50),
    _GiftItem(emoji: '💎', name: 'Diamante', coins: 100),
    _GiftItem(emoji: '👑', name: 'Corona', coins: 200),
    _GiftItem(emoji: '🚀', name: 'Cohete', coins: 500),
    _GiftItem(emoji: '🔥', name: 'Fuego', coins: 20),
    _GiftItem(emoji: '🎸', name: 'Guitarra', coins: 80),
    _GiftItem(emoji: '🍫', name: 'Chocolate', coins: 30),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Text(
                    'Enviar regalo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.monetization_on, color: Color(0xFFF97316), size: 16),
                        SizedBox(width: 4),
                        Text(
                          '1,250',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 12,
                runSpacing: 16,
                children: _gifts.map((gift) {
                  return _GiftCard(
                    gift: gift,
                    onTap: () {
                      context.read<MessageBloc>().add(
                        MessageEvent.sendMessage(
                          conversationId: conversationId,
                          content: gift.name,
                          type: MessageType.gift,
                          giftEmoji: gift.emoji,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  final _GiftItem gift;
  final VoidCallback onTap;

  const _GiftCard({required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: (MediaQuery.of(context).size.width - 64) / 4,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(gift.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(
              gift.name,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monetization_on, color: const Color(0xFFF97316).withValues(alpha: 0.8), size: 12),
                const SizedBox(width: 2),
                Text(
                  '${gift.coins}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
