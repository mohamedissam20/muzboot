import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/get_cart_items_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';

class CartRemoteDataSourceImplementation implements CartRemoteDataSourceAbstraction{
  final GetCartItemsHelper getCartItemsHelper;
  const CartRemoteDataSourceImplementation({required this.getCartItemsHelper,});

  @override
  Future<List<CartItem>> getCartItems({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    final Either<Failure,List<CartItem>> result = await getCartItemsHelper.getCartItems(accessToken: accessToken, userId: userId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<CartItem> cartItems) => cartItems,
    );
  }


}