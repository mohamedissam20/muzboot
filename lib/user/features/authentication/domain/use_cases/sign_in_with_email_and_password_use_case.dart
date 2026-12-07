import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class SignInWithEmailAndPasswordUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  SignInWithEmailAndPasswordUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, SessionEntity>> call({
    required String email,
    required String password,
    required bool rememberMe,
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.signInWithEmailAndPassword(
      email: email,
      password: password,
      rememberMe: rememberMe,
      cancelToken: cancelToken,
    );
  }
}
