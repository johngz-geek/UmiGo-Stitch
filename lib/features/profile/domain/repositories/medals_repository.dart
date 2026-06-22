import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/medal_entity.dart';

abstract class MedalsRepository {
  Future<Either<Failure, List<MedalEntity>>> getMedals();
}
