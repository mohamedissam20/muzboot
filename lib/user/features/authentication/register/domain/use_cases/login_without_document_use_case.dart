import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';

class LoginWithoutDocumentUseCase {
  final LoginWithEmailAndPasswordRepoAbstraction repoAbstraction;

  LoginWithoutDocumentUseCase({required this.repoAbstraction});

  Future<Either<AppError, Unit>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.loginWithoutDocument(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
