import 'package:dio/dio.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';

abstract class CartRemoteDataSourceAbstraction{
  Future<List<CartItem>> getCartItems({required String accessToken, required String userId, required CancelToken cancelToken,});
}