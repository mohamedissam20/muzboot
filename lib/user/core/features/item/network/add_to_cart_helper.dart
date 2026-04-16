import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';

class AddToCartHelper
    with ToFirestoreValueMixin, FirestoreAutoIdMixin, FromFirestoreValueMixin {
  final Dio dio;
  const AddToCartHelper({required this.dio});

  Future<Either<Failure, Unit>> addOfferToCart({
    required String accessToken,
    required String userId,
    required CartOfferModel cartOfferModel,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = firestoreAutoId();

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
      CartOfferModel.offerAddressHeadersEndPoint: firestoreValue(
        OfferAddressHeadersModel(
          offerPartition: cartOfferModel.offerAddressHeaders.offerPartition,
          offerBrand: cartOfferModel.offerAddressHeaders.offerBrand,
          offerId: cartOfferModel.offerAddressHeaders.offerId,
        ).toMap(),
      ),

      OfferModel.offerProductsEndPoint: firestoreValue(offerProductsFields),

      CartItem.itemQuantityEndPoint: firestoreValue(
        cartOfferModel.itemQuantity,
      ),

      CartItem.itemNotesEndPoint: firestoreValue(cartOfferModel.itemNotes),

      CartItem.itemIdEndPoint: firestoreValue(cartItemId),

      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          firestoreValue(true),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {"documentId": cartItemId},
        data: data,
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> addProductToCart({
    required String accessToken,
    required String userId,
    required CartProductModel cartProductModel,
    required CancelToken cancelToken,
  }) async {
    final String cartItemId = firestoreAutoId();

    final Map<String, dynamic> baseFields = {
      CartProductModel.productAddressHeadersEndPoint: firestoreValue(
        ProductAddressHeadersModel(
          productPartition:
              cartProductModel.productAddressHeaders.productPartition,
          productBrand: cartProductModel.productAddressHeaders.productBrand,
          productCategory:
              cartProductModel.productAddressHeaders.productCategory,
          productId: cartProductModel.productAddressHeaders.productId,
        ).toMap(),
      ),
      ProductModel.productSpecifiesEndPoint: firestoreValue(
        cartProductModel.productSpecifies,
      ),
      ProductModel.productAdditionsEndPoint: firestoreValue(
        cartProductModel.productAdditions,
      ),
      CartItem.itemQuantityEndPoint: firestoreValue(
        cartProductModel.itemQuantity,
      ),
      CartItem.itemNotesEndPoint: firestoreValue(cartProductModel.itemNotes),
      CartItem.itemIdEndPoint: firestoreValue(cartItemId),
      AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated:
          firestoreValue(false),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {"documentId": cartItemId},
        data: data,
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, CartOfferModel?>> checkCartOfferExistence({
    required String accessToken,
    required String userId,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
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

      final List data = result.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, fromFirestoreValue(v)),
      );

      return Right(CartOfferModel.fromJson(normalMapValues));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, CartProductModel?>> checkCartProductExistence({
    required String accessToken,
    required String userId,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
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

      final List data = result.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, fromFirestoreValue(v)),
      );

      return Right(CartProductModel.fromJson(normalMapValues));
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, bool>> checkOfferExistence({
    required String accessToken,
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeaders.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeaders.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeaders.offerId}",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch (e) {
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404) {
        return Right(false);
      } else {
        return Left(FailureMapper.fromException(e));
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, bool>> checkProductExistence({
    required String accessToken,
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeaders.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeaders.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeaders.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeaders.productId}",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch (e) {
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404) {
        return Right(false);
      } else {
        return Left(FailureMapper.fromException(e));
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> increaseCartOfferQuantity({
    required String accessToken,
    required String cartId,
    required String userId,
    required int totalQuantity,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {CartItem.itemQuantityEndPoint: firestoreValue(totalQuantity)},
    };

    try {
      await dio.patch(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$cartId",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {
          "updateMask.fieldPaths": CartItem.itemQuantityEndPoint,
        },
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> increaseCartProductQuantity({
    required String accessToken,
    required String cartId,
    required String userId,
    required int totalQuantity,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "fields": {CartItem.itemQuantityEndPoint: firestoreValue(totalQuantity)},
    };

    try {
      await dio.patch(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$cartId",
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {
          "updateMask.fieldPaths": CartItem.itemQuantityEndPoint,
        },
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
