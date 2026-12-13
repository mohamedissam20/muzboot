import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/user_profile_entity.dart';
import '../repository_abstraction/user_profile_repository_abstraction.dart';

class GetUserProfileUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  GetUserProfileUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, UserProfileEntity?>> call({
    required CancelToken cancelToken,
  }) {
    return userProfileRepositoryAbstraction.getUserProfile(
      cancelToken: cancelToken,
    );
  }
}
