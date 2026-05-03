import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import '../repository_abstraction/google_maps_repo_abstraction.dart';

class GetUserCurrentPositionUseCase {
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetUserCurrentPositionUseCase({required this.repoAbstraction});

  Future<Either<Failure, Position>> call() {
    return repoAbstraction.getUserCurrentPosition();
  }
}
