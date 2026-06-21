// lib/features/discover/domain/usecases/get_quick_chat_matches.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/room_entity.dart';
import '../repositories/discover_repository.dart';

class GetQuickChatMatchesUseCase implements UseCase<List<QuickChatEntity>, NoParams> {
  final DiscoverRepository repository;

  const GetQuickChatMatchesUseCase(this.repository);

  @override
  Future<Either<Failure, List<QuickChatEntity>>> call(NoParams params) {
    return repository.getQuickChatMatches();
  }
}
