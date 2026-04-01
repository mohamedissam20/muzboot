import 'package:dio/dio.dart';

abstract class CheckPhoneExistenceRemoteDataSourceAbstraction {
  Future<bool> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
}

