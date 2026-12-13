import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../repository_abstraction/user_profile_repository_abstraction.dart';

class SkipBasicInfoUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  SkipBasicInfoUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({required CancelToken cancelToken}) {
    return userProfileRepositoryAbstraction.skipBasicInfo(
      cancelToken: cancelToken,
    );
  }
}
