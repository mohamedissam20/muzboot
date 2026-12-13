import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class SignUpWithEmailAndPasswordUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  SignUpWithEmailAndPasswordUseCase({required this.authenticationRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({required String email, required String password, required String registrationAttemptId, required CancelToken cancelToken}) {
    return authenticationRepositoryAbstraction.signUpWithEmailAndPassword(email: email, password: password, registrationAttemptId: registrationAttemptId, cancelToken: cancelToken);
  }
}
