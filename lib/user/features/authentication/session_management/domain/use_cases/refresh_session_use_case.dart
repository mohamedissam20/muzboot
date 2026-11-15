import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class RefreshSessionUseCase {
  final SessionManagementRepositoryAbstraction repositoryAbstraction;

  RefreshSessionUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, SessionRefreshResultEntity>> call({
    required String refreshToken,
    required CancelToken cancelToken,
    required RefreshTokenStorageLocation storageLocation,
  }) {
    return repositoryAbstraction.refreshSession(
      refreshToken: refreshToken,
      cancelToken: cancelToken,
      storageLocation: storageLocation,
    );
  }
}
