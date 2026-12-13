import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/location_entity.dart';
import '../repository_abstraction/user_profile_repository_abstraction.dart';

class SaveLocationUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  SaveLocationUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, LocationEntity>> call({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) {
    return userProfileRepositoryAbstraction.saveLocation(
      latitude: latitude,
      longitude: longitude,
      name: name,
      written: written,
      cancelToken: cancelToken,
    );
  }
}
