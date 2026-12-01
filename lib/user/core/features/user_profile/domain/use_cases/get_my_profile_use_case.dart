import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';

class GetMyProfileUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  GetMyProfileUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, UserProfileLookupEntity>> call({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) => userProfileRepositoryAbstraction.getMyProfile(
    userId: userId,
    accessToken: accessToken,
    cancelToken: cancelToken,
  );
}
