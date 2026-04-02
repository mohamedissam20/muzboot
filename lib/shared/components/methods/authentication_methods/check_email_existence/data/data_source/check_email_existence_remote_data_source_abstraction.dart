import 'package:dio/dio.dart';

abstract class CheckEmailExistenceRemoteDataSourceAbstraction {
  Future<bool> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  });
}