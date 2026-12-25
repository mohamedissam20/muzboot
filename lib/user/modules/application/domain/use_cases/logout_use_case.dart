import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';

class LogoutUseCase {
  final ApplicationRepositoryAbstraction applicationRepositoryAbstraction;

  const LogoutUseCase({required this.applicationRepositoryAbstraction});

  Future<Either<Failure, LogoutResultEntity>> call({
    required CancelToken cancelToken,
    bool revokeRemoteSession = true,
  }) {
    return applicationRepositoryAbstraction.logout(
      cancelToken: cancelToken,
      revokeRemoteSession: revokeRemoteSession,
    );
  }
}
