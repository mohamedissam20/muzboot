import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/get_cart_items_helper.dart';
import 'package:shopping/shared/network_services/remove_from_cart_helper.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/features/get_item/data/get_item_remote_data_source_abstraction.dart';
import '../../../../../shared/network_services/get_offer_helper.dart';
import '../../../../../shared/network_services/get_product_helper.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_model.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_model.dart';

class CartRemoteDataSourceImplementation implements CartRemoteDataSourceAbstraction,GetItemRemoteDataSourceAbstraction{
  final GetCartItemsHelper getCartItemsHelper;
  final GetProductHelper getProductHelper;
  final GetOfferHelper getOfferHelper;
  final RemoveItemFromCartHelper removeItemFromCartHelper;
  const CartRemoteDataSourceImplementation({required this.getCartItemsHelper,required this.getProductHelper,required this.getOfferHelper,required this.removeItemFromCartHelper});

  @override
  Future<List<CartItem>> getCartItems({required String accessToken, required String userId, required CancelToken cancelToken}) async {
    final Either<Failure,List<CartItem>> result = await getCartItemsHelper.getCartItems(accessToken: accessToken, userId: userId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<CartItem> cartItems) => cartItems,
    );
  }

  @override
  Future<OfferModel> getOffer({required String? accessToken,required OfferAddressHeadersModel offerAddressHeadersModel,required CancelToken cancelToken}) async {
    final Either<Failure,OfferModel> result = await getOfferHelper.getOffer(accessToken: accessToken,offerAddressHeadersModel : offerAddressHeadersModel,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (OfferModel offerModel) => offerModel,
    );
  }

  @override
  Future<ProductModel> getProduct({required String? accessToken,required ProductAddressHeadersModel productAddressHeadersModel,required CancelToken cancelToken}) async {
    final Either<Failure,ProductModel> result = await getProductHelper.getProduct(accessToken: accessToken,productAddressHeadersModel: productAddressHeadersModel,cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (ProductModel productModel) => productModel,
    );
  }

  @override
  Future<Unit> removeItemFromCart({required String accessToken, required String userId, required String itemId, required CancelToken cancelToken})async {
    final Either<Failure,Unit> result = await removeItemFromCartHelper.removeItemFromCart(accessToken: accessToken, userId: userId, itemId: itemId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (_) => unit,
    );
  }


}