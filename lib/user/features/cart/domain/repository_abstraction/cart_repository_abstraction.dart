import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class CartRepositoryAbstraction {
  Future<Either<Failure, List>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
