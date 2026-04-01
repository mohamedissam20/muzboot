import 'package:dio/dio.dart';

abstract class SendEmailVerificationRemoteDataSourceAbstraction {
  Future<String> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  });
}