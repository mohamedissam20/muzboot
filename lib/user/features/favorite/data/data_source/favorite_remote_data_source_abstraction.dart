import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class FavoriteRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> deleteFakeLike({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
