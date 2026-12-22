import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/features/cart/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/data/models/cart_product_model.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> getCartProducts({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.delete(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> addProductToCart({
    required String userId,
    required Map<String, dynamic> data,
    required String cartProductId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      jwt: JwtType.stored,
      queryParameters: {"documentId": cartProductId},
      data: data,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> checkProductExistence({
    required ProductAddressHeadersModel productAddressHeaders,
    required CancelToken cancelToken,
  }) async {
    return dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeaders.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeaders.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeaders.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeaders.productId}",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> increaseCartProductQuantity({
    required String cartId,
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.patch(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$cartId",
      data: data,
      jwt: JwtType.stored,
      queryParameters: {
        "updateMask.fieldPaths": CartProductModel.productQuantityEndPoint,
      },
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> checkCartProductExistence({
    required String userId,
    required String productId,
    required String productFieldPath,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId:runQuery",
      cancelToken: cancelToken,
      jwt: JwtType.stored,
      data: {
        "structuredQuery": {
          "from": [
            {"collectionId": ServerEndPoints.cartCollection},
          ],
          "where": {
            "fieldFilter": {
              "field": {"fieldPath": productFieldPath},
              "op": "EQUAL",
              "value": {"stringValue": productId},
            },
          },
          "limit": 1,
        },
      },
    );
  }
}
