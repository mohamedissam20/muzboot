import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordUseCase {
  final LoginWithEmailAndPasswordRepoAbstraction repoAbstraction;

  LoginWithEmailAndPasswordUseCase({required this.repoAbstraction});

  Future<Either<AppError, LoginOrSignUpResultEntity>> call({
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
