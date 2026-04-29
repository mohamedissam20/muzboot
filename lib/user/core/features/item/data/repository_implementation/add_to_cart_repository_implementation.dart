import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';

import '../models/product_models/product_address_headers_model.dart';
import '../models/offers_models/cart_offer_model.dart';

class AddToCartRepositoryImplementation
    implements AddToCartRepositoryAbstraction {
  final AddToCartRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const AddToCartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<AppError, Unit>> addOfferToCart({
    required String userId,
    required CartOfferEntity cartOfferEntity,
    required CancelToken cancelToken,
  }) async {
    final CartOfferModel cartOfferModel = CartOfferModel(
      offerAddressHeaders: cartOfferEntity.offerAddressHeaders,
      offerProducts: cartOfferEntity.offerProducts,
      itemQuantity: cartOfferEntity.itemQuantity,
      itemNotes: cartOfferEntity.itemNotes,
      cartItemId: cartOfferEntity.cartItemId,
    );
    return await remoteDataSourceAbstraction.addOfferToCart(
      userId: userId,
      cartOfferModel: cartOfferModel,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Unit>> addProductToCart({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  }) async {
    final CartProductModel cartProductModel = CartProductModel(
      productAddressHeaders: cartProductEntity.productAddressHeaders,
      productSpecifies: cartProductEntity.productSpecifies,
      productAdditions: cartProductEntity.productAdditions,
      itemQuantity: cartProductEntity.itemQuantity,
      itemNotes: cartProductEntity.itemNotes,
      cartItemId: cartProductEntity.cartItemId,
    );
    return await remoteDataSourceAbstraction.addProductToCart(
      userId: userId,
      cartProductModel: cartProductModel,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, bool>> checkOfferExistence({
    required OfferAddressHeadersEntity offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final OfferAddressHeadersModel offerAddressHeadersModel =
        OfferAddressHeadersModel(
          offerPartition: offerAddressHeaders.offerPartition,
          offerBrand: offerAddressHeaders.offerBrand,
          offerId: offerAddressHeaders.offerId,
        );
    return await remoteDataSourceAbstraction.checkOfferExistence(
      offerAddressHeaders: offerAddressHeadersModel,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, bool>> checkProductExistence({
    required ProductAddressHeadersEntity productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final ProductAddressHeadersModel productAddressHeadersModel =
        ProductAddressHeadersModel(
          productPartition: productAddressHeaders.productPartition,
          productBrand: productAddressHeaders.productBrand,
          productCategory: productAddressHeaders.productCategory,
          productId: productAddressHeaders.productId,
        );
    return await remoteDataSourceAbstraction.checkProductExistence(
      productAddressHeaders: productAddressHeadersModel,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Unit>> increaseCartItemQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await remoteDataSourceAbstraction.increaseCartItemQuantity(
      cartId: cartId,
      totalQuantity: totalQuantity,
      userId: userId,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, CartOfferEntity?>> checkCartOfferExistence({
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.checkCartOfferExistence(
      userId: userId,
      offerId: offerId,
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (result) {
      if (result == null) return Right(null);

      return Right(
        CartOfferEntity(
          offerAddressHeaders: result.offerAddressHeaders,
          offerProducts: result.offerProducts,
          itemQuantity: result.itemQuantity,
          itemNotes: result.itemNotes,
          cartItemId: result.cartItemId,
        ),
      );
    });
  }

  @override
  Future<Either<AppError, CartProductEntity?>> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction.checkCartProductExistence(
      userId: userId,
      productId: productId,
      cancelToken: cancelToken,
    );
    return result.fold((error) => Left(error), (result) {
      if (result == null) return Right(null);

      return Right(
        CartProductEntity(
          productAddressHeaders: result.productAddressHeaders,
          productSpecifies: result.productSpecifies,
          productAdditions: result.productAdditions,
          itemQuantity: result.itemQuantity,
          itemNotes: result.itemNotes,
          cartItemId: result.cartItemId,
        ),
      );
    });
  }
}
