import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../../../failures/failure_mapper.dart';

class AddToCartRemoteDataSourceImplementation
    implements AddToCartRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const AddToCartRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, Unit>> addOfferToCart({
    required String userId,
    required CartOfferModel cartOfferModel,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = FirestoreMapper.firestoreAutoId();

    final List<Map<String, dynamic>> offerProductsFields = [];

    for (final offerProduct in cartOfferModel.offerProducts) {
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
      CartOfferModel.offerAddressHeadersEndPoint:
          FirestoreMapper.firestoreValue(
            OfferAddressHeadersModel(
              offerPartition: cartOfferModel.offerAddressHeaders.offerPartition,
              offerBrand: cartOfferModel.offerAddressHeaders.offerBrand,
              offerId: cartOfferModel.offerAddressHeaders.offerId,
            ).toMap(),
          ),

      OfferModel.offerProductsEndPoint: FirestoreMapper.firestoreValue(
        offerProductsFields,
      ),

      CartItem.itemQuantityEndPoint: FirestoreMapper.firestoreValue(
        cartOfferModel.itemQuantity,
      ),

      CartItem.itemNotesEndPoint: FirestoreMapper.firestoreValue(
        cartOfferModel.itemNotes,
      ),

      CartItem.itemIdEndPoint: FirestoreMapper.firestoreValue(cartItemId),

      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          FirestoreMapper.firestoreValue(true),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final Either<AppError, Response> response = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      queryParameters: {"documentId": cartItemId},
      data: data,
      cancelToken: cancelToken,
    );

    return response.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<AppError, Unit>> addProductToCart({
    required String userId,
    required CartProductModel cartProductModel,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = FirestoreMapper.firestoreAutoId();

    final Map<String, dynamic> baseFields = {
      CartProductModel.productAddressHeadersEndPoint:
          FirestoreMapper.firestoreValue(
            ProductAddressHeadersModel(
              productPartition:
                  cartProductModel.productAddressHeaders.productPartition,
              productBrand: cartProductModel.productAddressHeaders.productBrand,
              productCategory:
                  cartProductModel.productAddressHeaders.productCategory,
              productId: cartProductModel.productAddressHeaders.productId,
            ).toMap(),
          ),
      ProductModel.productSpecifiesEndPoint: FirestoreMapper.firestoreValue(
        cartProductModel.productSpecifies,
      ),
      ProductModel.productAdditionsEndPoint: FirestoreMapper.firestoreValue(
        cartProductModel.productAdditions,
      ),
      CartItem.itemQuantityEndPoint: FirestoreMapper.firestoreValue(
        cartProductModel.itemQuantity,
      ),
      CartItem.itemNotesEndPoint: FirestoreMapper.firestoreValue(
        cartProductModel.itemNotes,
      ),
      CartItem.itemIdEndPoint: FirestoreMapper.firestoreValue(cartItemId),
      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          FirestoreMapper.firestoreValue(false),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final Either<AppError, Response> response = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      queryParameters: {"documentId": cartItemId},
      data: data,
      cancelToken: cancelToken,
    );

    return response.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<AppError, bool>> checkOfferExistence({
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    try {
      await dioHelper.dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeaders.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeaders.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeaders.offerId}",
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch (e, st) {
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404) {
        return Right(false);
      } else {
        return throw FailureMapper.fromObject(e, st);
      }
    } catch (e, st) {
      return throw FailureMapper.fromObject(e, st);
    }
  }

  @override
  Future<Either<AppError, bool>> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    try {
      await dioHelper.dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeaders.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeaders.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeaders.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeaders.productId}",
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch (e, st) {
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404) {
        return Right(false);
      } else {
        return Left(FailureMapper.fromObject(e, st));
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<AppError, Unit>> increaseCartItemQuantity({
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

    final Either<AppError, Response> response = await dioHelper.patchAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$cartId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {"updateMask.fieldPaths": CartItem.itemQuantityEndPoint},
      cancelToken: cancelToken,
    );

    return response.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (_) => Right(unit),
    );
  }

  @override
  Future<Either<AppError, CartOfferModel?>> checkCartOfferExistence({
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      cancelToken: cancelToken,
      accessToken: UserAccessToken(),
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.cartCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "fieldFilter": {
              "field": {
                "fieldPath":
                    "${CartOfferModel.offerAddressHeadersEndPoint}.${OfferModel.offerIdEndPoint}",
              },
              "op": "EQUAL",
              "value": {"stringValue": offerId},
            },
          },
          "limit": 1,
        },
      },
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        final List data = response.data as List;

        if (data.isEmpty) return Right(null);

        final doc = data.first['document'];
        if (doc == null) return Right(null);

        final Map<String, dynamic> fields = doc['fields'];

        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.firestoreValue(v)),
        );

        return Right(CartOfferModel.fromJson(normalMapValues));
      },
    );
  }

  @override
  Future<Either<AppError, CartProductModel?>> checkCartProductExistence({
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      cancelToken: cancelToken,
      accessToken: UserAccessToken(),
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.cartCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "fieldFilter": {
              "field": {
                "fieldPath":
                    "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}",
              },
              "op": "EQUAL",
              "value": {"stringValue": productId},
            },
          },
          "limit": 1,
        },
      },
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        final List data = response.data as List;

        if (data.isEmpty) return Right(null);

        final doc = data.first['document'];
        if (doc == null) return Right(null);

        final Map<String, dynamic> fields = doc['fields'];

        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.firestoreValue(v)),
        );

        return Right(CartProductModel.fromJson(normalMapValues));
      },
    );
  }
}
