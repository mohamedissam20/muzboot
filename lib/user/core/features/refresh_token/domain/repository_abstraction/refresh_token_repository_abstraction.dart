import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RefreshTokenRepositoryAbstraction {
  Future<Either<Failure, SessionEntity>> refreshCurrentSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SessionEntity>> refreshRememberedSession({
    required CancelToken cancelToken,
  });
}
