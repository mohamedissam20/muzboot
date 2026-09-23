import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class CartRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
