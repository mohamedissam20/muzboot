import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../error/app_error.dart';

abstract class EmailCheckAndSendVerificationRepositoryAbstraction {
  Future<Either<AppError, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  });
}
