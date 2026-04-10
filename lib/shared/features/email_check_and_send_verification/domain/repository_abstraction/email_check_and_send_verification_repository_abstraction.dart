import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';

abstract class EmailCheckAndSendVerificationRepositoryAbstraction {
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  });
}
