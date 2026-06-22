import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/failures.dart';
import '../../../../injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/medal_entity.dart';
import '../../domain/repositories/medals_repository.dart';
import '../widgets/medal_card.dart';

class MedalsPage extends StatefulWidget {
  const MedalsPage({super.key});

  @override
  State<MedalsPage> createState() => _MedalsPageState();
}

class _MedalsPageState extends State<MedalsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String _errorMessage = '';
  List<MedalEntity> _medals = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMedals();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMedals() async {
    final result = await getIt<MedalsRepository>().getMedals();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = _mapFailureToMessage(failure);
        });
      },
      (medals) {
        setState(() {
          _isLoading = false;
          _medals = medals;
        });
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    return failure.message;
  }

  List<MedalEntity> _filterMedals(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return _medals;
      case 1:
        return _medals.where((m) => m.isUnlocked).toList();
      case 2:
        return _medals.where((m) => !m.isUnlocked).toList();
      default:
        return _medals;
    }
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
          l10n.medals,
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
            Tab(text: l10n.allMedals),
            Tab(text: l10n.unlocked),
            Tab(text: l10n.locked),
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
        _MedalGrid(medals: _filterMedals(0)),
        _MedalGrid(medals: _filterMedals(1)),
        _MedalGrid(medals: _filterMedals(2)),
      ],
    );
  }
}

class _MedalGrid extends StatelessWidget {
  final List<MedalEntity> medals;

  const _MedalGrid({required this.medals});

  @override
  Widget build(BuildContext context) {
    if (medals.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noMedalsYet,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: medals.length,
      itemBuilder: (context, index) {
        return MedalCard(medal: medals[index]);
      },
    );
  }
}
