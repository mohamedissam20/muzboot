import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class SendPasswordRecoveryEmailUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  SendPasswordRecoveryEmailUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.sendPasswordRecoveryEmail(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
