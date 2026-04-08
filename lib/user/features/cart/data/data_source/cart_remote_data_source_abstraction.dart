import 'package:dio/dio.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

abstract class CartRemoteDataSourceAbstraction{
  Future<List<CartItemWithRealValuesAbstractClass>> getCartItems({required String accessToken, required String userId, required CancelToken cancelToken,});
  Future<void> removeItemFromCart({required String accessToken, required String userId, required String itemId, required CancelToken cancelToken,});
}