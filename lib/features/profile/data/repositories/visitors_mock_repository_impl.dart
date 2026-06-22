import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/visitor_entity.dart';
import '../../domain/repositories/visitors_repository.dart';

@LazySingleton(as: VisitorsRepository)
class VisitorsMockRepositoryImpl implements VisitorsRepository {
  final List<VisitorEntity> _visitors = [
    VisitorEntity(
      id: 'vis_1',
      userName: 'MariaStar',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      visitedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      isNew: true,
    ),
    VisitorEntity(
      id: 'vis_2',
      userName: 'CarlosG',
      avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400',
      visitedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isNew: true,
    ),
    VisitorEntity(
      id: 'vis_3',
      userName: 'AnaT',
      avatarUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400',
      visitedAt: DateTime.now().subtract(const Duration(hours: 2)),
      isNew: false,
    ),
    VisitorEntity(
      id: 'vis_4',
      userName: 'LuisM',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
      visitedAt: DateTime.now().subtract(const Duration(hours: 5)),
      isNew: false,
    ),
    VisitorEntity(
      id: 'vis_5',
      userName: 'SofiaG',
      avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400',
      visitedAt: DateTime.now().subtract(const Duration(days: 1)),
      isNew: false,
    ),
    VisitorEntity(
      id: 'vis_6',
      userName: 'DiegoR',
      avatarUrl: 'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=400',
      visitedAt: DateTime.now().subtract(const Duration(days: 2)),
      isNew: false,
    ),
  ];

  @override
  Future<Either<Failure, List<VisitorEntity>>> getVisitors() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_visitors));
  }
}
