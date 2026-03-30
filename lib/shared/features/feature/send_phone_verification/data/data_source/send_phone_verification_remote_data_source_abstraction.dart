import 'package:dio/dio.dart';

abstract class SendPhoneVerificationRemoteDataSourceAbstraction {
  Future<String> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
}