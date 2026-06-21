// lib/features/discover/presentation/pages/discover_main_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../bloc/discover_bloc.dart';
import '../bloc/discover_event.dart';
import '../bloc/discover_state.dart';
import '../widgets/category_chips.dart';
import '../widgets/discover_search_bar.dart';
import '../widgets/room_card.dart';

class DiscoverMainPage extends StatefulWidget {
  const DiscoverMainPage({super.key});

  @override
  State<DiscoverMainPage> createState() => _DiscoverMainPageState();
}

class _DiscoverMainPageState extends State<DiscoverMainPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<DiscoverBloc>().add(
      const DiscoverEvent.loadNearbyRooms(lat: 19.43, lng: -99.13),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'UmiGo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _LocationChip(),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.green[400],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '3.2k Live',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DiscoverSearchBar(
                controller: _searchController,
                onChanged: (q) => context.read<DiscoverBloc>().add(
                  DiscoverEvent.searchQueryChanged(q),
                ),
              ),
            ),
          ),
          // Category chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: BlocBuilder<DiscoverBloc, DiscoverState>(
                buildWhen: (prev, curr) => prev.selectedCategory != curr.selectedCategory,
                builder: (context, state) {
                  return CategoryChips(
                    selectedCategory: state.selectedCategory.isEmpty ? 'All' : state.selectedCategory,
                    onSelected: (cat) {
                      context.read<DiscoverBloc>().add(
                        DiscoverEvent.categorySelected(cat == 'All' ? '' : cat),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          // Action cards grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _ActionCardsGrid(
                onVoiceMatch: () => context.push('/discover/voice-match'),
                onPartyRoom: () {},
                onGameMatch: () => context.push('/discover/game-room'),
                onQuickChat: () => context.push('/discover/quick-chat'),
              ),
            ),
          ),
          // Section header for rooms
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nearby Rooms',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/discover/map'),
                    child: const Row(
                      children: [
                        Text(
                          'Map',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.primary,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Room list
          BlocBuilder<DiscoverBloc, DiscoverState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              if (state.errorMessage.isNotEmpty && state.rooms.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text(
                      state.errorMessage,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }
              final filtered = _filterRooms(state);
              if (filtered.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No rooms found',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }
              return SliverList.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  return RoomCard(
                    room: filtered[index],
                    onJoinTap: () {},
                  );
                },
              );
            },
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  List<dynamic> _filterRooms(DiscoverState state) {
    var list = state.rooms;
    final cat = state.selectedCategory.toLowerCase();
    if (cat.isNotEmpty && cat != 'all') {
      list = list.where((r) => r.category?.toLowerCase() == cat).toList();
    }
    final q = state.searchQuery.toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((r) => r.title.toLowerCase().contains(q)).toList();
    }
    return list;
  }
}

class _LocationChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_on,
            color: AppColors.secondary,
            size: 14,
          ),
          const SizedBox(width: 4),
          const Text(
            'Galaxy',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            Icons.expand_more,
            color: Colors.white.withValues(alpha: 0.6),
            size: 14,
          ),
        ],
      ),
    );
  }
}

class _ActionCardsGrid extends StatelessWidget {
  final VoidCallback? onVoiceMatch;
  final VoidCallback? onPartyRoom;
  final VoidCallback? onGameMatch;
  final VoidCallback? onQuickChat;

  const _ActionCardsGrid({
    this.onVoiceMatch,
    this.onPartyRoom,
    this.onGameMatch,
    this.onQuickChat,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      _CardData(
        title: 'Voice Match',
        subtitle: 'Start matching',
        icon: Icons.mic,
        gradient: AppColors.voiceGradient,
        onTap: onVoiceMatch,
      ),
      _CardData(
        title: 'Party Room',
        subtitle: 'Multi-chat',
        icon: Icons.celebration,
        gradient: AppColors.partyGradient,
        onTap: onPartyRoom,
      ),
      _CardData(
        title: 'Game Match',
        subtitle: 'Play together',
        icon: Icons.sports_esports,
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onGameMatch,
      ),
      _CardData(
        title: 'Quick Chat',
        subtitle: 'Make friends',
        icon: Icons.waving_hand,
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFFA78BFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: onQuickChat,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return GestureDetector(
          onTap: card.onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: card.gradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: card.gradient.colors.first.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      card.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Start',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      card.icon,
                      color: Colors.white.withValues(alpha: 0.35),
                      size: 32,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback? onTap;

  _CardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.onTap,
  });
}
