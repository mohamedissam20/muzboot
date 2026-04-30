import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/data_source/add_to_cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class AddToCartRemoteDataSourceImplementation
    implements AddToCartRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const AddToCartRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, Response>> addItemToCart({
    required String userId,
    required Map<String, dynamic> data,
    required String cartItemId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      queryParameters: {"documentId": cartItemId},
      data: data,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> checkOfferExistence({
    required OfferAddressHeadersModel offerAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeaders.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeaders.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeaders.offerId}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeaders.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeaders.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeaders.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeaders.productId}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> increaseCartItemQuantity({
    required String cartId,
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patchAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$cartId",
      data: data,
      accessToken: UserAccessToken(),
      queryParameters: {"updateMask.fieldPaths": CartItem.itemQuantityEndPoint},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> checkCartItemExistence({
    required String userId,
    required String itemId,
    required String itemFieldPath,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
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
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {"fieldPath": itemFieldPath},
                    "op": "EQUAL",
                    "value": {"stringValue": itemId},
                  },
                },
                {
                  "fieldFilter": {
                    "field": {"fieldPath": "__name__"},
                    "op": "GREATER_THAN_OR_EQUAL",
                    "value": {
                      "referenceValue":
                          "projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/",
                    },
                  },
                },
                {
                  "fieldFilter": {
                    "field": {"fieldPath": "__name__"},
                    "op": "LESS_THAN",
                    "value": {
                      "referenceValue":
                          "projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/\uf8ff",
                    },
                  },
                },
              ],
            },
          },
          "limit": 1,
        },
      },
    );
  }
}
