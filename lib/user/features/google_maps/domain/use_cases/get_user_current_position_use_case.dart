import 'package:dartz/dartz.dart';
import 'package:shopping/user/features/google_maps/domain/repo_abstraction/google_maps_repo_abstraction.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import 'package:geolocator/geolocator.dart';


class GetUserCurrentPositionUseCase{
  final GoogleMapsRepoAbstraction repoAbstraction;

  GetUserCurrentPositionUseCase({required this.repoAbstraction});

  Future<Either<Failure,Position>> call()=> repoAbstraction.getUserCurrentPosition();
}