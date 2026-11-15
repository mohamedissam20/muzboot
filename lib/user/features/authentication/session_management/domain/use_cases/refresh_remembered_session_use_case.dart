import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class RefreshRememberedSessionUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  RefreshRememberedSessionUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, SessionRefreshResultEntity>> call({
    required CancelToken cancelToken,
  }) {
    return sessionManagementRepositoryAbstraction.refreshRememberedSession(
      cancelToken: cancelToken,
    );
  }
}
