import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';

abstract class UserProfileRepositoryAbstraction {
  Future<Either<Failure, UserProfileLookupEntity>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, CompletedUserProfileEntity>> completeMyProfile({
    required String userId,
    required String accessToken,
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  });
}
