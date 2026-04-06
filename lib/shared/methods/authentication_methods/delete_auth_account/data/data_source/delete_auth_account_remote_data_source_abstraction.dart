import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class DeleteAuthAccountRemoteDataSourceAbstraction {
  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}

