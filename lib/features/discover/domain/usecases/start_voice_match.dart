// lib/features/discover/domain/usecases/start_voice_match.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/room_entity.dart';
import '../repositories/discover_repository.dart';

class StartVoiceMatchUseCase implements UseCase<VoiceMatchEntity, NoParams> {
  final DiscoverRepository repository;

  const StartVoiceMatchUseCase(this.repository);

  @override
  Future<Either<Failure, VoiceMatchEntity>> call(NoParams params) {
    return repository.startVoiceMatch();
  }
}
