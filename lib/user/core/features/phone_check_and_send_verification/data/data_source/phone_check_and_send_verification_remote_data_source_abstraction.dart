import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required String smsCode,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
