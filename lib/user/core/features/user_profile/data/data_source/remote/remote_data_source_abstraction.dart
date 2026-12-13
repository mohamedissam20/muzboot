import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required String gender,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> skipBasicInfo({
    required CancelToken cancelToken,
  });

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

  Future<Either<Failure, Response>> getUserProfile({
    required CancelToken cancelToken,
  });
}
