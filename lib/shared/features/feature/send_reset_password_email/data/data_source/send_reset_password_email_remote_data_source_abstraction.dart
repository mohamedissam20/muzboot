import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SendResetPasswordEmailRemoteDataSourceAbstraction {
  Future<Unit> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  });
}

