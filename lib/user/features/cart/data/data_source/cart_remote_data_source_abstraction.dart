import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class CartRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Response>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
