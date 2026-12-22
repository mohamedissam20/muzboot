import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/core/features/logout/domain/repository_abstraction/logout_repository_abstraction.dart';

class LogoutUseCase {
  final LogoutRepositoryAbstraction logoutRepositoryAbstraction;

  const LogoutUseCase({required this.logoutRepositoryAbstraction});

  Future<Either<Failure, LogoutResultEntity>> call({
    required CancelToken cancelToken,
    bool revokeRemoteSession = true,
  }) {
    return logoutRepositoryAbstraction.logout(
      cancelToken: cancelToken,
      revokeRemoteSession: revokeRemoteSession,
    );
  }
}
