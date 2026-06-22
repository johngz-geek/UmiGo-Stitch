import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/conversation_entity.dart';
import '../bloc/message_bloc.dart';
import '../bloc/message_event.dart';
import '../bloc/message_state.dart';
import '../widgets/conversation_list_item.dart';
import '../widgets/global_chat_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

class MessageMainPage extends StatefulWidget {
  const MessageMainPage({super.key});

  @override
  State<MessageMainPage> createState() => _MessageMainPageState();
}

class _MessageMainPageState extends State<MessageMainPage> {
  @override
  void initState() {
    super.initState();
    context.read<MessageBloc>().add(const MessageEvent.loadConversations());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      body: SafeArea(
        child: BlocBuilder<MessageBloc, MessageState>(
          builder: (context, state) {
            final l10n = AppLocalizations.of(context)!;
            final filtered = state.conversations.where((c) {
              return switch (state.activeTab) {
                MessageTab.all => true,
                MessageTab.friends => c.type == ConversationType.private,
                MessageTab.official => c.type == ConversationType.official,
              };
            }).toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.tabMessage, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                        Row(
                          children: [
                            _CircleButton(icon: Icons.search, onTap: () {}),
                            const SizedBox(width: 8),
                            _CircleButton(icon: Icons.more_vert, onTap: () {}),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: GlobalChatCard(
                            title: l10n.globalChat,
                            subtitle: l10n.members('1,204'),
                            icon: Icons.public,
                            gradientColors: const [Color(0xFF8B5CF6), Color(0xFFF97316)],
                            onTap: () => context.push('/message/global-chat'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlobalChatCard(
                            title: l10n.family,
                            subtitle: l10n.onlineCount('5'),
                            icon: Icons.family_restroom,
                            gradientColors: const [Color(0xFF3B82F6), Color(0xFF06B6D4)],
                            onTap: () => context.push('/message/family-chat'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: List.generate(3, (index) {
                        final labels = [l10n.all, l10n.friends, l10n.official];
                        final isActive = state.activeTab.index == index;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => context.read<MessageBloc>().add(MessageEvent.tabChanged(index)),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: isActive ? const Color(0xFF8B5CF6) : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(
                                labels[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isActive ? const Color(0xFF8B5CF6) : Colors.white.withValues(alpha: 0.5),
                                  fontSize: 14,
                                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final conv = filtered[index];
                      return ConversationListItem(
                        conversation: conv,
                        onTap: () {
                          if (conv.type == ConversationType.official) {
                            context.push('/message/official');
                          } else {
                            context.push('/message/chat', extra: conv);
                          }
                        },
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 20),
      ),
    );
  }
}
