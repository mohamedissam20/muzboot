import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class VerifyEmailOtpUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  VerifyEmailOtpUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, AuthenticationUserEntity>> call({
    required String email,
    required String token,
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.verifyEmailOtp(
      email: email,
      token: token,
      cancelToken: cancelToken,
    );
  }
}
