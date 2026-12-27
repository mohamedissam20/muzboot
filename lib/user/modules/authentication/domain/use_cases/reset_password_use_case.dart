import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class ResetPasswordUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  ResetPasswordUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, AuthenticationUserEntity>> call({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.resetPassword(
      password: password,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
