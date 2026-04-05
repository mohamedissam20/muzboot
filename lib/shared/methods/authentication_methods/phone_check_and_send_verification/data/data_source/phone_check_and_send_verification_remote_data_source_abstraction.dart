import 'package:dio/dio.dart';

abstract class PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<bool> checkPhoneExistence({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken});
  Future<String> sendPhoneVerification({required String fullPhoneNumberWithPlusAndCountryKey, required CancelToken cancelToken});
}
