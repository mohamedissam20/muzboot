import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';

import '../../user/core/shared_entities_and_models/cart/cart_item.dart';
import '../../user/core/shared_entities_and_models/cart/offer/cart_offer_model.dart';
import '../app_constants.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../shared_entities_and_models/address_headers/product/product_address_headers_model.dart';
import '../shared_entities_and_models/item/offer/offer_model.dart';
import '../shared_entities_and_models/item/offer/offer_product_model.dart';
import 'firebase_helpers.dart';

class AddOfferToCartHelper with ToFirestoreValueMixin, FirestoreAutoIdMixin {
  final Dio dio;
  const AddOfferToCartHelper({required this.dio});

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
}
