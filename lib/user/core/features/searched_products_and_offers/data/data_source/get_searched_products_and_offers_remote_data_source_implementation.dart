import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';

class GetSearchedProductsAndOffersRemoteDataSourceImplementation
    implements GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const GetSearchedProductsAndOffersRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, Response>> searchProducts({
    required String searchText,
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
              "collectionId": ServerEndPoints.productsCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {"fieldPath": ProductModel.productNameEndPoint},
                    "op": "GREATER_THAN_OR_EQUAL",
                    "value": {"stringValue": searchText},
                  },
                },
                {
                  "fieldFilter": {
                    "field": {"fieldPath": ProductModel.productNameEndPoint},
                    "op": "LESS_THAN_OR_EQUAL",
                    "value": {"stringValue": "$searchText\uf8ff"},
                  },
                },
              ],
            },
          },
          "orderBy": [
            {
              "field": {"fieldPath": ProductModel.productNameEndPoint},
              "direction": "ASCENDING",
            },
          ],
        },
      },
    );
  }

  @override
  Future<Either<AppError, Response>> searchOffers({
    required String searchText,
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
              "collectionId": ServerEndPoints.offersCollection,
              "allDescendants": true,
            },
          ],
          "where": {
            "compositeFilter": {
              "op": "AND",
              "filters": [
                {
                  "fieldFilter": {
                    "field": {"fieldPath": OfferModel.offerNameEndPoint},
                    "op": "GREATER_THAN_OR_EQUAL",
                    "value": {"stringValue": searchText},
                  },
                },
                {
                  "fieldFilter": {
                    "field": {"fieldPath": OfferModel.offerNameEndPoint},
                    "op": "LESS_THAN_OR_EQUAL",
                    "value": {"stringValue": "$searchText\uf8ff"},
                  },
                },
              ],
            },
          },
          "orderBy": [
            {
              "field": {"fieldPath": OfferModel.offerNameEndPoint},
              "direction": "ASCENDING",
            },
          ],
        },
      },
    );
  }
}
