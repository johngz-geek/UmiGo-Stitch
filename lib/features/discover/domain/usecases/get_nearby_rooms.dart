// lib/features/discover/domain/usecases/get_nearby_rooms.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/room_entity.dart';
import '../repositories/discover_repository.dart';

class GetNearbyRoomsUseCase implements UseCase<List<RoomEntity>, GetNearbyRoomsParams> {
  final DiscoverRepository repository;

  const GetNearbyRoomsUseCase(this.repository);

  @override
  Future<Either<Failure, List<RoomEntity>>> call(GetNearbyRoomsParams params) {
    return repository.getNearbyRooms(
      lat: params.lat,
      lng: params.lng,
      category: params.category,
    );
  }
}

class GetNearbyRoomsParams extends Equatable {
  final double lat;
  final double lng;
  final String? category;

  const GetNearbyRoomsParams({
    required this.lat,
    required this.lng,
    this.category,
  });

  @override
  List<Object?> get props => [lat, lng, category];
}
