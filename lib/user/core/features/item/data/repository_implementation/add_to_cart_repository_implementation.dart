import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/repository_abstraction/add_to_cart_repository_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../../failures/network_failures/network_failures.dart';
import '../models/product_models/product_address_headers_model.dart';
import '../models/offers_models/cart_offer_model.dart';

class AddToCartRepositoryImplementation
    implements AddToCartRepositoryAbstraction {
  final AddToCartRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  const AddToCartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> addOfferToCart({
    required String userId,
    required CartOfferEntity cartOfferEntity,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = FirestoreMapper.firestoreAutoId();

    final List<Map<String, dynamic>> offerProductsFields = [];

    for (final offerProduct in cartOfferEntity.offerProducts) {
      offerProductsFields.add({
        OfferProductModel.offerProductEndPoint: ProductAddressHeadersModel(
          productPartition:
              offerProduct.productAddressHeadersEntity.productPartition,
          productBrand: offerProduct.productAddressHeadersEntity.productBrand,
          productCategory:
              offerProduct.productAddressHeadersEntity.productCategory,
          productId: offerProduct.productAddressHeadersEntity.productId,
        ).toMap(),

        OfferProductModel.offerProductOfferPiecesEndPoint:
            offerProduct.offerProductOfferPieces,

        ProductModel.productSpecifiesEndPoint: offerProduct.productSpecifies,

        ProductModel.productAdditionsEndPoint: offerProduct.productAdditions,
      });
    }

    final Map<String, dynamic> baseFields = {
      CartOfferModel
          .offerAddressHeadersEndPoint: FirestoreMapper.firestoreValue(
        OfferAddressHeadersModel(
          offerPartition: cartOfferEntity.offerAddressHeaders.offerPartition,
          offerBrand: cartOfferEntity.offerAddressHeaders.offerBrand,
          offerId: cartOfferEntity.offerAddressHeaders.offerId,
        ).toMap(),
      ),

      OfferModel.offerProductsEndPoint: FirestoreMapper.firestoreValue(
        offerProductsFields,
      ),

      CartItem.itemQuantityEndPoint: FirestoreMapper.firestoreValue(
        cartOfferEntity.itemQuantity,
      ),

      CartItem.itemNotesEndPoint: FirestoreMapper.firestoreValue(
        cartOfferEntity.itemNotes,
      ),

      CartItem.itemIdEndPoint: FirestoreMapper.firestoreValue(cartItemId),

      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          FirestoreMapper.firestoreValue(true),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final result = await remoteDataSourceAbstraction.addItemToCart(
      userId: userId,
      data: data,
      cartItemId: cartItemId,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) => Left(failure), (_) => Right(unit));
  }

  @override
  Future<Either<Failure, Unit>> addProductToCart({
    required String userId,
    required CartProductEntity cartProductEntity,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = FirestoreMapper.firestoreAutoId();

    final Map<String, dynamic> baseFields = {
      CartProductModel
          .productAddressHeadersEndPoint: FirestoreMapper.firestoreValue(
        ProductAddressHeadersModel(
          productPartition:
              cartProductEntity.productAddressHeaders.productPartition,
          productBrand: cartProductEntity.productAddressHeaders.productBrand,
          productCategory:
              cartProductEntity.productAddressHeaders.productCategory,
          productId: cartProductEntity.productAddressHeaders.productId,
        ).toMap(),
      ),
      ProductModel.productSpecifiesEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productSpecifies,
      ),
      ProductModel.productAdditionsEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.productAdditions,
      ),
      CartItem.itemQuantityEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.itemQuantity,
      ),
      CartItem.itemNotesEndPoint: FirestoreMapper.firestoreValue(
        cartProductEntity.itemNotes,
      ),
      CartItem.itemIdEndPoint: FirestoreMapper.firestoreValue(cartItemId),
      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          FirestoreMapper.firestoreValue(false),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final result = await remoteDataSourceAbstraction.addItemToCart(
      userId: userId,
      data: data,
      cartItemId: cartItemId,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) => Left(failure), (_) => Right(unit));
  }

  @override
  Future<Either<Failure, bool>> checkOfferExistence({
    required OfferAddressHeadersEntity offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    final OfferAddressHeadersModel offerAddressHeadersModel =
        OfferAddressHeadersModel(
          offerPartition: offerAddressHeaders.offerPartition,
          offerBrand: offerAddressHeaders.offerBrand,
          offerId: offerAddressHeaders.offerId,
        );

    final result = await remoteDataSourceAbstraction.checkOfferExistence(
      offerAddressHeaders: offerAddressHeadersModel,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) {
      if (failure is NotFoundFailure) {
        return Right(false);
      } else {
        return Left(failure);
      }
    }, (_) => Right(true));
  }

  @override
  Future<Either<Failure, bool>> checkProductExistence({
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
    final result = await remoteDataSourceAbstraction.checkProductExistence(
      productAddressHeaders: productAddressHeadersModel,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) {
      if (failure is NotFoundFailure) {
        return Right(false);
      } else {
        return Left(failure);
      }
    }, (_) => Right(true));
  }

  @override
  Future<Either<Failure, Unit>> increaseCartItemQuantity({
    required String cartId,
    required int totalQuantity,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {
        CartItem.itemQuantityEndPoint: FirestoreMapper.firestoreValue(
          totalQuantity,
        ),
      },
    };

    final Either<Failure, Response> response = await remoteDataSourceAbstraction
        .increaseCartItemQuantity(
          cartId: cartId,
          data: data,
          userId: userId,
          cancelToken: cancelToken,
        );

    return response.fold(
      (Failure failure) => Left(failure),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<Failure, CartItem?>> checkCartItemExistence({
    required String userId,
    required String itemId,
    required bool isOffer,
    required CancelToken cancelToken,
  }) async {
    final String itemFieldPath = isOffer
        ? "${CartOfferModel.offerAddressHeadersEndPoint}.${OfferModel.offerIdEndPoint}"
        : "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}";

    final result = await remoteDataSourceAbstraction.checkCartItemExistence(
      userId: userId,
      itemId: itemId,
      cancelToken: cancelToken,
      itemFieldPath: itemFieldPath,
    );

    return result.fold((Failure failure) => Left(failure), (Response response) {
      final List data = response.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
      );

      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print(normalMapValues);
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');
      print('======================================================================================================');

      if (isOffer) {
        CartOfferModel cartOfferModel = CartOfferModel.fromJson(
          normalMapValues,
        );

        return Right(cartOfferModel.toEntity());
      } else {
        final CartProductModel cartProductModel = CartProductModel.fromJson(
          normalMapValues,
        );

        return Right(cartProductModel.toEntity());
      }
    });
  }
}
