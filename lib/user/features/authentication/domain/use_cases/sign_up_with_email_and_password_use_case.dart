import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class SignUpWithEmailAndPasswordUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  SignUpWithEmailAndPasswordUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticationUserEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    return authenticationRepositoryAbstraction.signUpWithEmailAndPassword(
      email: email,
      password: password,
      cancelToken: cancelToken,
    );
  }
}
