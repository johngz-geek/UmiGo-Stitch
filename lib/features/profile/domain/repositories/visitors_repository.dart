import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/visitor_entity.dart';

abstract class VisitorsRepository {
  Future<Either<Failure, List<VisitorEntity>>> getVisitors();
}
