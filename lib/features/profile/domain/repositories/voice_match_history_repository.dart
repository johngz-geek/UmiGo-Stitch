import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/voice_match_history_entity.dart';

abstract class VoiceMatchHistoryRepository {
  Future<Either<Failure, List<VoiceMatchHistoryEntity>>> getVoiceMatchHistory();
}
