import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/google_maps_methods/get_user_current_position/domain/repository_abstraction/get_user_current_position_repo_abstraction.dart';

class GetUserCurrentPositionUseCase {
  final GetUserCurrentPositionRepoAbstraction repoAbstraction;

  GetUserCurrentPositionUseCase({required this.repoAbstraction});

  Future<Either<Failure, Position>> call() {
    return repoAbstraction.getUserCurrentPosition();
  }
}
