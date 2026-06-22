import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/moment_entity.dart';

abstract class MomentsRepository {
  Future<Either<Failure, List<MomentEntity>>> getMoments();
}
