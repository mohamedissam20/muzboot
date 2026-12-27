import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import '../entities/location_coordinates_entity.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetUserCurrentPositionUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetUserCurrentPositionUseCase({required this.repoAbstraction});

  Future<Either<Failure, LocationCoordinatesEntity>> call() {
    return repoAbstraction.getUserCurrentPosition();
  }
}
