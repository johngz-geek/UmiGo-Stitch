import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/gift_entity.dart';

abstract class GiftsRepository {
  Future<Either<Failure, List<GiftEntity>>> getGifts();
}
