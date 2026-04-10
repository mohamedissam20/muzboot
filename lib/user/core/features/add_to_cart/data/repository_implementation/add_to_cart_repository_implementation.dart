import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/add_to_cart/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/reposetory_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/offer/cart_offer_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/product/cart_product_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/cart/product/cart_product_model.dart';

import '../../../../../../shared/failures/failure_mapper.dart';
import '../../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../../../../shared_entities_and_models/cart/offer/cart_offer_model.dart';

class AddToCartRepositoryImplementation
    implements AddToCartRepositoryAbstraction {
  final AddToCartRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const AddToCartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> addOfferToCart({
    required String accessToken,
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
    try {
      final Unit result = await remoteDataSourceAbstraction.addOfferToCart(
        accessToken: accessToken,
        userId: userId,
        cartOfferModel: cartOfferModel,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> addProductToCart({
    required String accessToken,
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
    try {
      final Unit result = await remoteDataSourceAbstraction.addProductToCart(
        accessToken: accessToken,
        userId: userId,
        cartProductModel: cartProductModel,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkOfferExistence({
    required String accessToken,
    required OfferAddressHeadersEntity offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final OfferAddressHeadersModel offerAddressHeadersModel =
        OfferAddressHeadersModel(
          offerPartition: offerAddressHeaders.offerPartition,
          offerBrand: offerAddressHeaders.offerBrand,
          offerId: offerAddressHeaders.offerId,
        );
    try {
      final bool result = await remoteDataSourceAbstraction.checkOfferExistence(
        accessToken: accessToken,
        offerAddressHeaders: offerAddressHeadersModel,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkProductExistence({
    required String accessToken,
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
    try {
      final bool result = await remoteDataSourceAbstraction
          .checkProductExistence(
            accessToken: accessToken,
            productAddressHeaders: productAddressHeadersModel,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> increaseCartOfferQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction
          .increaseCartOfferQuantity(
            accessToken: accessToken,
            cartId: cartId,
            totalQuantity: totalQuantity,
            userId: userId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Unit result = await remoteDataSourceAbstraction
          .increaseCartProductQuantity(
            accessToken: accessToken,
            cartId: cartId,
            totalQuantity: totalQuantity,
            userId: userId,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, CartOfferEntity?>> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    try {
      final CartOfferEntity? result = await remoteDataSourceAbstraction
          .checkCartOfferExistence(
            accessToken: accessToken,
            userId: userId,
            offerId: offerId,
            cancelToken: cancelToken,
          );
      if (result != null) {
        return Right(
          CartOfferEntity(
            offerAddressHeaders: result.offerAddressHeaders,
            offerProducts: result.offerProducts,
            itemQuantity: result.itemQuantity,
            itemNotes: result.itemNotes,
            cartItemId: result.cartItemId,
          ),
        );
      } else {
        return Right(null);
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, CartProductEntity?>> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    try {
      final CartProductEntity? result = await remoteDataSourceAbstraction
          .checkCartProductExistence(
            accessToken: accessToken,
            userId: userId,
            productId: productId,
            cancelToken: cancelToken,
          );
      if (result != null) {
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
      } else {
        return Right(null);
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
