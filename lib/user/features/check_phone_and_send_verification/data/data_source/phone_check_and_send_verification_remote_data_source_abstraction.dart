import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required String smsCode,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
