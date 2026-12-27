import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/user_profile_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';

abstract class ApplicationRepositoryAbstraction {
  Future<Either<Failure, UserProfileEntity>> getUserProfile({
    required AuthenticationUserEntity authenticationUserEntity,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, LogoutResultEntity>> logout({
    required CancelToken cancelToken,
    bool revokeRemoteSession = true,
  });
}
