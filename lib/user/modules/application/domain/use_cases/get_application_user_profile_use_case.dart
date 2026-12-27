import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/user_profile_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';

class GetApplicationUserProfileUseCase {
  final ApplicationRepositoryAbstraction applicationRepositoryAbstraction;

  const GetApplicationUserProfileUseCase({
    required this.applicationRepositoryAbstraction,
  });

  Future<Either<Failure, UserProfileEntity>> call({
    required AuthenticationUserEntity authenticationUserEntity,
    required CancelToken cancelToken,
  }) {
    return applicationRepositoryAbstraction.getUserProfile(
      authenticationUserEntity: authenticationUserEntity,
      cancelToken: cancelToken,
    );
  }
}
