import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';

import '../../user/core/shared_entities_and_models/cart/cart_item.dart';
import '../../user/core/shared_entities_and_models/cart/product/cart_product_model.dart';
import '../app_constants.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/item/product/product_model.dart';

class AddProductToCartHelper with ToFirestoreValueMixin, FirestoreAutoIdMixin {
  final Dio dio;
  const AddProductToCartHelper({required this.dio});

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
}
