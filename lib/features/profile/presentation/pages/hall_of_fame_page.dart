import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/failures.dart';
import '../../../../injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/hall_of_fame_entity.dart';
import '../../domain/repositories/hall_of_fame_repository.dart';
import '../widgets/hall_of_fame_item.dart';

class HallOfFamePage extends StatefulWidget {
  const HallOfFamePage({super.key});

  @override
  State<HallOfFamePage> createState() => _HallOfFamePageState();
}

class _HallOfFamePageState extends State<HallOfFamePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String _errorMessage = '';
  List<HallOfFameEntity> _hallOfFame = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadHallOfFame();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHallOfFame() async {
    final result = await getIt<HallOfFameRepository>().getHallOfFame();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = _mapFailureToMessage(failure);
        });
      },
      (list) {
        setState(() {
          _isLoading = false;
          _hallOfFame = list;
        });
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    return failure.message;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.hallOfFame,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF8B5CF6),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
          tabs: [
            Tab(text: l10n.charmRanking),
            Tab(text: l10n.battleRanking),
          ],
        ),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
      );
    }
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          _errorMessage,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }
    return TabBarView(
      controller: _tabController,
      children: [
        _RankingList(items: _hallOfFame),
        _RankingList(items: _hallOfFame),
      ],
    );
  }
}

class _RankingList extends StatelessWidget {
  final List<HallOfFameEntity> items;

  const _RankingList({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noRankingsYet,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
      );
    }

    final top3 = items.where((i) => i.rank <= 3).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final rest = items.where((i) => i.rank > 3).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));

    return CustomScrollView(
      slivers: [
        if (top3.isNotEmpty)
          SliverToBoxAdapter(
            child: _PodiumSection(top3: top3),
          ),
        SliverList.separated(
          itemCount: rest.length,
          separatorBuilder: (_, __) =>
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          itemBuilder: (context, index) {
            return HallOfFameItem(item: rest[index]);
          },
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }
}

class _PodiumSection extends StatelessWidget {
  final List<HallOfFameEntity> top3;

  const _PodiumSection({required this.top3});

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (top3.length >= 2) _PodiumCard(item: top3[1], rankColor: _rankColor(2)),
          if (top3.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _PodiumCard(item: top3[0], rankColor: _rankColor(1), isFirst: true),
            ),
          if (top3.length >= 3) _PodiumCard(item: top3[2], rankColor: _rankColor(3)),
        ],
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final HallOfFameEntity item;
  final Color rankColor;
  final bool isFirst;

  const _PodiumCard({
    required this.item,
    required this.rankColor,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = isFirst ? 72.0 : 56.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: size / 2,
              backgroundImage: NetworkImage(item.avatarUrl),
              onBackgroundImageError: (_, __) {},
            ),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: rankColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.star,
                color: Colors.black,
                size: isFirst ? 16 : 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          item.userName,
          style: TextStyle(
            color: Colors.white,
            fontSize: isFirst ? 14 : 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${item.score}',
          style: TextStyle(
            color: rankColor,
            fontSize: isFirst ? 13 : 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
