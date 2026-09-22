import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
