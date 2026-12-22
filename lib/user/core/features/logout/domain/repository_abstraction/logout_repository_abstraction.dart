import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';

abstract class LogoutRepositoryAbstraction {
  Future<Either<Failure, LogoutResultEntity>> logout({
    required CancelToken cancelToken,
    bool revokeRemoteSession = true,
  });
}
