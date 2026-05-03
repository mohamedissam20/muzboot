import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class GetUserDataRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
