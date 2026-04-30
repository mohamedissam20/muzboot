import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
