import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SetPinRemoteDataSourceAbstraction {
  Future<Unit> setPin({
    required String accessToken,
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  });
}

