import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> skipLocation({
    required CancelToken cancelToken,
  });
}
