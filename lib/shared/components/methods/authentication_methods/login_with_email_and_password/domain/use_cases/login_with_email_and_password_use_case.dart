import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/login_with_email_and_password/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';

class LoginWithEmailAndPasswordUseCase {
  final LoginWithEmailAndPasswordRepoAbstraction repoAbstraction;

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
