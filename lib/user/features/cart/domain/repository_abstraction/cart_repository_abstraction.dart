import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

abstract class CartRepositoryAbstraction {
  Future<Either<AppError, List>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<AppError, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
