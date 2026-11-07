import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';

class CleanupOrphanedAuthAccountUseCase {
  final LoginWithEmailAndPasswordRepoAbstraction repoAbstraction;

  CleanupOrphanedAuthAccountUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.cleanupOrphanedAuthAccount(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
