import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class DeletsRemoteDataSourceAbstraction {
  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteDocument({
    required String accessToken,
    required String documentPath,
    required CancelToken cancelToken,
  });
}

