import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/search_products/data/data_source/get_searched_products_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';

class GetSearchedProductsRemoteDataSourceImplementation
    implements GetSearchedProductsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;

  const GetSearchedProductsRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<Failure, Response>> searchProducts({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      cancelToken: cancelToken,
      jwt: JwtType.stored,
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
}
