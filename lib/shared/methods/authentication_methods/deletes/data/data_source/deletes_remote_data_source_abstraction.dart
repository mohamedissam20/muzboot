import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class DeletesRemoteDataSourceAbstraction {
  Future<Unit> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Unit> deleteDocument({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
