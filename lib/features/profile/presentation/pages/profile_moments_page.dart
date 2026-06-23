import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/failures.dart';
import '../../../../injection.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/moment_entity.dart';
import '../../domain/repositories/moments_repository.dart';
import '../widgets/moment_card.dart';

class ProfileMomentsPage extends StatefulWidget {
  const ProfileMomentsPage({super.key});

  @override
  State<ProfileMomentsPage> createState() => _ProfileMomentsPageState();
}

class _ProfileMomentsPageState extends State<ProfileMomentsPage> {
  bool _isLoading = true;
  String _errorMessage = '';
  List<MomentEntity> _moments = [];

  @override
  void initState() {
    super.initState();
    _loadMoments();
  }

  Future<void> _loadMoments() async {
    final result = await getIt<MomentsRepository>().getMoments();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = _mapFailureToMessage(failure);
        });
      },
      (moments) {
        setState(() {
          _isLoading = false;
          _moments = moments;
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
          l10n.moments,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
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
    if (_moments.isEmpty) {
      return Center(
        child: Text(
          l10n.noMomentsYet,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _moments.length,
      itemBuilder: (context, index) {
        return MomentCard(moment: _moments[index]);
      },
    );
  }
}
