import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordUseCase {
  final RegisterRepositoryAbstraction repoAbstraction;

  LoginWithEmailAndPasswordUseCase({required this.repoAbstraction});

  Future<Either<Failure, LoginOrSignUpResultEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.loginWithEmailAndPassword(
      email: email,
      password: password,
      cancelToken: cancelToken,
    );
  }
}
