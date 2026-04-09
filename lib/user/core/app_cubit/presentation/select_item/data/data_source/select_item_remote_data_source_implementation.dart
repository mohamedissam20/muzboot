import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/add_offer_to_cart.dart';
import 'package:shopping/shared/network_services/add_product_to_cart.dart';
import 'package:shopping/shared/network_services/check_cart_offer_existence_helper.dart';
import 'package:shopping/shared/network_services/check_cart_product_existence_helper.dart';
import 'package:shopping/shared/network_services/check_offer_existence_helper.dart';
import 'package:shopping/shared/network_services/check_product_existence_helper.dart';
import 'package:shopping/shared/network_services/increase_cart_offer_quantity_helper.dart';
import 'package:shopping/shared/network_services/increase_cart_product_quantity_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import 'package:shopping/user/core/features/add_to_cart/data/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/offer/cart_offer_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/product/cart_product_model.dart';

import '../../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../../../shared/failures/failure_mapper.dart';

class SelectItemRemoteDataSourceImplementation
    implements AddToCartRemoteDataSourceAbstraction {
  final AddProductToCartHelper addProductToCartHelper;
  final AddOfferToCartHelper addOfferToCartHelper;
  final CheckProductExistenceHelper checkProductExistenceHelper;
  final CheckOfferExistenceHelper checkOfferExistenceHelper;
  final IncreaseCartProductQuantityHelper increaseCartProductQuantityHelper;
  final IncreaseCartOfferQuantityHelper increaseCartOfferQuantityHelper;
  final CheckCartOfferExistenceHelper checkCartOfferExistenceHelper;
  final CheckCartProductExistenceHelper checkCartProductExistenceHelper;

  const SelectItemRemoteDataSourceImplementation({
    required this.addProductToCartHelper,
    required this.addOfferToCartHelper,
    required this.checkProductExistenceHelper,
    required this.checkOfferExistenceHelper,
    required this.increaseCartProductQuantityHelper,
    required this.increaseCartOfferQuantityHelper,
    required this.checkCartOfferExistenceHelper,
    required this.checkCartProductExistenceHelper,
  });

  @override
  Future<Unit> addOfferToCart({
    required String accessToken,
    required String userId,
    required CartOfferModel cartOfferModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await addOfferToCartHelper
        .addOfferToCart(
          accessToken: accessToken,
          userId: userId,
          cartOfferModel: cartOfferModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> addProductToCart({
    required String accessToken,
    required String userId,
    required CartProductModel cartProductModel,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await addProductToCartHelper
        .addProductToCart(
          accessToken: accessToken,
          userId: userId,
          cartProductModel: cartProductModel,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<bool> checkOfferExistence({
    required String accessToken,
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkOfferExistenceHelper
        .checkOfferExistence(
          accessToken: accessToken,
          offerAddressHeaders: offerAddressHeaders,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExisted) => isExisted,
    );
  }

  @override
  Future<bool> checkProductExistence({
    required String accessToken,
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, bool> result = await checkProductExistenceHelper
        .checkProductExistence(
          accessToken: accessToken,
          productAddressHeaders: productAddressHeaders,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (bool isExisted) => isExisted,
    );
  }

  @override
  Future<Unit> increaseCartOfferQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await increaseCartOfferQuantityHelper
        .increaseCartOfferQuantity(
          accessToken: accessToken,
          cartId: cartId,
          userId: userId,
          totalQuantity: totalQuantity,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<Unit> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await increaseCartProductQuantityHelper
        .increaseCartProductQuantity(
          accessToken: accessToken,
          cartId: cartId,
          userId: userId,
          totalQuantity: totalQuantity,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }

  @override
  Future<CartOfferModel?> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, CartOfferModel?> result =
        await checkCartOfferExistenceHelper.checkCartOfferExistence(
          accessToken: accessToken,
          userId: userId,
          offerId: offerId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (CartOfferModel? cartOfferModel) => cartOfferModel,
    );
  }

  @override
  Future<CartProductModel?> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, CartProductModel?> result =
        await checkCartProductExistenceHelper.checkCartProductExistence(
          accessToken: accessToken,
          userId: userId,
          productId: productId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (CartProductModel? cartProductModel) => cartProductModel,
    );
  }
}
