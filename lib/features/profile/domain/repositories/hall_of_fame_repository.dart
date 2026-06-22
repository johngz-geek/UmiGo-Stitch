import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/hall_of_fame_entity.dart';

abstract class HallOfFameRepository {
  Future<Either<Failure, List<HallOfFameEntity>>> getHallOfFame();
}
