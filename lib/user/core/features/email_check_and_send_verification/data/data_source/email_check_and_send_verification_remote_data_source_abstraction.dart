import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  Future<bool> checkEmailExistence({required String email, required CancelToken cancelToken});
  Future<String> sendEmailVerification({required String email, required CancelToken cancelToken});
  Future<Unit> sendResetPasswordEmail({required String email, required CancelToken cancelToken});
}
