import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';

import '../failures/failure_abstract_class.dart';

class CheckCartItemExistenceHelper {
  final DioHelper dioHelper;
  const CheckCartItemExistenceHelper({required this.dioHelper});

  Future<Either<Failure, CartItem?>> searchCartProducts({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      accessToken: AppConstants.accessToken,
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
              "value": {"stringValue": itemId},
            },
          },
          "limit": 1,
        },
      },
    );

    return result.fold((failure) => Left(failure), (response) {
      final List data = response.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, dioHelper.fromFirestoreValue(v)),
      );

      return Right(CartProductModel.fromJson(normalMapValues));
    });
  }

  // ================= OFFERS =================

  Future<Either<Failure, CartItem?>> searchCartOffers({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      accessToken: AppConstants.accessToken,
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
              "value": {"stringValue": itemId},
            },
          },
          "limit": 1,
        },
      },
    );

    return result.fold((failure) => Left(failure), (response) {
      final List data = response.data as List;

      if (data.isEmpty) return Right(null);

      final doc = data.first['document'];
      if (doc == null) return Right(null);

      final Map<String, dynamic> fields = doc['fields'];

      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, dioHelper.fromFirestoreValue(v)),
      );

      return Right(CartOfferModel.fromJson(normalMapValues));
    });
  }

  // ================= PUBLIC SEARCH =================

  Future<Either<Failure, CartItem?>> checkCartItemExistence({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final results = await Future.wait<Either<Failure, CartItem?>>([
      searchCartProducts(
        userId: userId,
        itemId: itemId,
        cancelToken: cancelToken,
      ),
      searchCartOffers(
        userId: userId,
        itemId: itemId,
        cancelToken: cancelToken,
      ),
    ]);

    if (cancelToken.isCancelled) {
      return const Right(null);
    }

    final productEither = results[0];
    final offerEither = results[1];

    return productEither.fold((failure) => Left(failure), (product) {
      if (product != null) return Right(product);

      return offerEither.fold((failure) => Left(failure), (offer) {
        if (offer != null) return Right(offer);
        return const Right(null);
      });
    });
  }
}
