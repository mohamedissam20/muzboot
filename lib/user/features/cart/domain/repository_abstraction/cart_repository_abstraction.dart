import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';

abstract class CartRepositoryAbstraction{
  Future<Either<Failure,List<CartItem>>> getCartItems({required String accessToken, required String userId,required CancelToken cancelToken,});
  Future<Either<Failure,Unit>> removeItemFromCart({required String accessToken, required String userId, required String itemId, required CancelToken cancelToken,});
}