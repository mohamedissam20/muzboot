import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class FavoriteRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> deleteFakeLike({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  });
}
