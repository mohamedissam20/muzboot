import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../../user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import '../../user/core/features/item/data/models/offers_models/offer_product_model.dart';
import '../../user/core/features/item/data/models/product_models/product_model.dart';
import 'firebase_helpers.dart';

class SubmitOfferHelper with ToFirestoreValueMixin,FirestoreAutoIdMixin{
  final Dio dio;
  const SubmitOfferHelper({required this.dio});

  Future<Either<Failure,Unit>> submitOffer({
    required String? accessToken,
    required OfferModel offerModel,
    required CancelToken cancelToken,
  })
  async {

    final String offerId = firestoreAutoId();

    final List<Map<String, dynamic>> offerProductsFields = [];

    for (final offerProduct in offerModel.offerProducts) {
      offerProductsFields.add({
        OfferProductModel.offerProductEndPoint: ProductAddressHeadersModel(
          productPartition: offerProduct.productAddressHeadersEntity.productPartition,
          productBrand: offerProduct.productAddressHeadersEntity.productBrand,
          productCategory: offerProduct.productAddressHeadersEntity.productCategory,
          productId: offerProduct.productAddressHeadersEntity.productId,
        ).toMap(),

        OfferProductModel.offerProductOfferPiecesEndPoint: offerProduct.offerProductOfferPieces,

        ProductModel.productSpecifiesEndPoint: offerProduct.productSpecifies,

        ProductModel.productAdditionsEndPoint: offerProduct.productAdditions,
      });
    }

    final Map<String, dynamic> baseFields = {
      OfferModel.offerIdEndPoint: firestoreValue(offerId),
      OfferModel.offerProductsEndPoint: firestoreValue(offerProductsFields),
      OfferModel.offerNameEndPoint: firestoreValue(offerModel.offerName),
      OfferModel.offerDescriptionEndPoint: firestoreValue(offerModel.offerDescription),
      OfferModel.offerNewPriceEndPoint: firestoreValue(offerModel.offerNewPrice),
      OfferModel.offerExpirationDateEndPoint: firestoreValue(offerModel.offerExpirationDate),
      OfferModel.offerMaxPiecesEndPoint: firestoreValue(offerModel.offerMaxPieces),
      OfferModel.offerPartitionEndPoint: firestoreValue(offerModel.offerPartition),
      OfferModel.offerBrandEndPoint: firestoreValue(offerModel.offerBrand),
      OfferModel.offerFullStarsEndPoint: firestoreValue(0),
      OfferModel.offerHalfStarsEndPoint: firestoreValue(0),
      OfferModel.offerEmptyStarsEndPoint: firestoreValue(5),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    try {
      await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents/${ServerEndPoints
            .partitionsCollection}/${offerModel
            .offerPartition}/${ServerEndPoints
            .brandsCollection}/${offerModel
            .offerBrand}/${ServerEndPoints
            .offersCollection}",
        options: Options(
          headers: {
            "Content-Type": "application/json",
            if (accessToken != null) "Authorization": 'Bearer $accessToken',
          },
        ),
        queryParameters: {"documentId": offerId},
        data: data,
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}