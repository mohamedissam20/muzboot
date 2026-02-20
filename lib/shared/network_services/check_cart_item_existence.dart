import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_model.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class CheckCartItemExistenceHelper with FromFirestoreValueMixin{
  final Dio dio;
  const CheckCartItemExistenceHelper({required this.dio});

  Future<CartItem?> searchCartProducts({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  })
  async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      options: Options(
        headers: {
          "Authorization" : 'Bearer $accessToken'
        },
      ),
      cancelToken: cancelToken,
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.cartCollection,
              "allDescendants": true
            }
          ],
          "where": {
            "fieldFilter": {
              "field": {
                "fieldPath": "${CartProductModel.productAddressHeadersEndPoint}.${ProductModel.productIdEndPoint}"
              },
              "op": "EQUAL",
              "value": {
                "stringValue": itemId,
              }
            }
          },
          "limit": 1
        }
      },
    );

    final List data = result.data as List;

    if (data.isEmpty) return null;

    final doc = data.first['document'];
    if (doc == null) return null;

    final Map<String, dynamic> fields = doc['fields'];

    final normalMapValues = fields.map((k, v) => MapEntry(k, fromFirestoreValue(v)));

    return CartProductModel.fromJson(normalMapValues);
  }

  // ================= OFFERS =================

  Future<CartItem?> searchCartOffers({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  })
  async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      options: Options(
        headers: {
          "Authorization" : 'Bearer $accessToken'
        },
      ),
      cancelToken: cancelToken,
      data: {
        "structuredQuery": {
          "from": [
            {
              "collectionId": ServerEndPoints.cartCollection,
              "allDescendants": true
            }
          ],
          "where": {
            "fieldFilter": {
              "field": {
                "fieldPath": "${CartOfferModel.offerAddressHeadersEndPoint}.${OfferModel.offerIdEndPoint}"
              },
              "op": "EQUAL",
              "value": {
                "stringValue": itemId,
              }
            }
          },
          "limit": 1
        }
      },
    );

    final List data = result.data as List;

    if (data.isEmpty) return null;

    final doc = data.first['document'];
    if (doc == null) return null;

    final Map<String, dynamic> fields = doc['fields'];

    final normalMapValues = fields.map((k, v) => MapEntry(k, fromFirestoreValue(v)));

    return CartOfferModel.fromJson(normalMapValues);
  }

  // ================= PUBLIC SEARCH =================

  Future<Either<Failure, CartItem?>> checkCartItemExistence({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  })
  async {
    try {
      final results = await Future.wait<CartItem?>([
        searchCartProducts(
          accessToken: accessToken,
          userId: userId,
          itemId: itemId,
          cancelToken: cancelToken,
        ),
        searchCartOffers(
          accessToken: accessToken,
          userId: userId,
          itemId: itemId,
          cancelToken: cancelToken,
        ),
      ]);

      if (cancelToken.isCancelled) {
        return const Right(null);
      }

      final CartItem? product = results[0];
      final CartItem? offer = results[1];

      if (product != null) {
        return Right(product);
      }

      if (offer != null) {
        return Right(offer);
      }

      return const Right(null);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }


  // Future<Either<Failure,CartItem?>> checkCartItemExistence({
  //   required String accessToken,
  //   required String userId,
  //   required String itemId,
  //   required CancelToken cancelToken,
  // })
  // async {
  //   try {
  //     final Response result = await dio.get(
  //       "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
  //           .projectId}/databases/(default)/documents/${ServerEndPoints
  //           .usersCollection}/$userId/${ServerEndPoints
  //           .cartCollection}/$itemId",
  //       options: Options(
  //         headers: {
  //           "Authorization": 'Bearer $accessToken'
  //         },
  //       ),
  //       cancelToken: cancelToken,
  //     );
  //
  //     final Map<String, dynamic> fields = result.data["fields"];
  //     final Map<String,dynamic> normalMapValues = fields.map((String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
  //     if(normalMapValues[AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] == true){
  //       return Right(CartOfferModel.fromJson(normalMapValues));
  //     }
  //     else{
  //       return Right(CartProductModel.fromJson(normalMapValues));
  //     }
  //   } on DioException catch(e){
  //     final response = e.response;
  //     final status = response?.statusCode;
  //     if (status == 404){
  //       return Right(null);
  //     }
  //     else{
  //       return Left(FailureMapper.fromException(e));
  //     }
  //   } on Exception catch (e) {
  //     return Left(FailureMapper.fromException(e));
  //   }
  // }
}