import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> loginWithEmailAndPassword({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });
}
