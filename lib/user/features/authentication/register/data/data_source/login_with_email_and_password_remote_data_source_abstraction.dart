import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> loginWithEmailAndPassword({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
