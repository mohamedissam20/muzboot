import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../../user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import '../../user/core/features/item/data/models/offers_models/offer_product_model.dart';
import '../../user/core/features/item/data/models/product_models/product_model.dart';

class SubmitOfferHelper {
  final DioHelper dioHelper;
  const SubmitOfferHelper({required this.dioHelper});

  Future<Either<AppError, Unit>> submitOffer({
    required String? accessToken,
    required OfferModel offerModel,
    required CancelToken cancelToken,
  }) async {
    final String offerId = FirestoreMapper.firestoreAutoId();

    final List<Map<String, dynamic>> offerProductsFields = [];

    for (final offerProduct in offerModel.offerProducts) {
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
      OfferModel.offerIdEndPoint: FirestoreMapper.firestoreValue(offerId),
      OfferModel.offerProductsEndPoint: FirestoreMapper.firestoreValue(
        offerProductsFields,
      ),
      OfferModel.offerNameEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerName,
      ),
      OfferModel.offerDescriptionEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerDescription,
      ),
      OfferModel.offerNewPriceEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerNewPrice,
      ),
      OfferModel.offerExpirationDateEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerExpirationDate,
      ),
      OfferModel.offerMaxPiecesEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerMaxPieces,
      ),
      OfferModel.offerPartitionEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerPartition,
      ),
      OfferModel.offerBrandEndPoint: FirestoreMapper.firestoreValue(
        offerModel.offerBrand,
      ),
      OfferModel.offerFullStarsEndPoint: FirestoreMapper.firestoreValue(0),
      OfferModel.offerHalfStarsEndPoint: FirestoreMapper.firestoreValue(0),
      OfferModel.offerEmptyStarsEndPoint: FirestoreMapper.firestoreValue(5),
    };

    final Map<String, dynamic> data = {"fields": baseFields};

    final response = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerModel.offerPartition}/${ServerEndPoints.brandsCollection}/${offerModel.offerBrand}/${ServerEndPoints.offersCollection}",
      options: Options(headers: {"Content-Type": "application/json"}),
      queryParameters: {"documentId": offerId},
      accessToken: SpecialAccessToken(accessToken!),
      data: data,
      cancelToken: cancelToken,
    );

    return response.fold((failure) => Left(failure), (response) => Right(unit));
  }
}
