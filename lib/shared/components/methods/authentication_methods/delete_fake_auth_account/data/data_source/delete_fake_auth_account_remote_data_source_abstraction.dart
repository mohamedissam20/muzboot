import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class DeleteFakeAuthAccountRemoteDataSourceAbstraction {
  Future<Unit> deleteFakeAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}

