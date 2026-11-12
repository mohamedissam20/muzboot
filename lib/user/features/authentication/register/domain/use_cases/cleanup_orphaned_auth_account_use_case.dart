import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';

class CleanupOrphanedAuthAccountUseCase {
  final RegisterRepositoryAbstraction repoAbstraction;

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
