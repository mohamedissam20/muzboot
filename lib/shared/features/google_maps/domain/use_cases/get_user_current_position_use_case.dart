import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';

class GetUserCurrentPositionUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetUserCurrentPositionUseCase({required this.repoAbstraction});

  Future<Either<Failure, Position>> call() {
    return repoAbstraction.getUserCurrentPosition();
  }
}
