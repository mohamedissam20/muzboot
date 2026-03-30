import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class DeleteFakeImageRemoteDataSourceAbstraction {
  Future<Unit> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });
}

