import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class LikeAndDislikeRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> like({
    required String userId,
    required Map<String, dynamic> data,
    required String itemId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> unlike({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
