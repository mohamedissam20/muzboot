import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class PhoneCheckAndSendVerificationRepositoryAbstraction {
  Future<Either<AppError, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
}
