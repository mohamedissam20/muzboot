import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'package:shopping/shared/shared_entities_and_models/list_adn_load_more_result/offer_list_and_load_more_entity.dart';

class LoadMoreBrandOffersHelper with FromFirestoreValueMixin {
  final Dio dio;
  LoadMoreBrandOffersHelper({required this.dio});

  Future<ProductModel> _fetchProduct({
    required String? accessToken,
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.get(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      options: accessToken == null
          ? null
          : Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
    );

    final fields = result.data["fields"] as Map<String, dynamic>;
    return ProductModel.fromJson(
      fields.map((k, v) => MapEntry(k.toString(), fromFirestoreValue(v))),
    );
  }

  Future<Either<Failure, OfferListAndLoadMoreEntity>> loadMoreBrandOffers({
    required String? accessToken,
    required String partitionId,
    required String brandId,
    required int brandOffersListLength,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}/$brandId/${ServerEndPoints.offersCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List documents = result.data["documents"] ?? [];

      int remainingItems = documents.length - brandOffersListLength;
      int fetchCount = remainingItems >= 10 ? 10 : remainingItems;

      if (fetchCount == 0) {
        return Right(
          OfferListAndLoadMoreEntity(
            offers: [],
            loadMoreButtonStatus: HideButton(),
          ),
        );
      }

      bool isThereAnyError = false;
      Failure? firstFailure;

      final int startValueIndex = brandOffersListLength;
      final int endValueIndex = startValueIndex + fetchCount;

      final List<OfferWithRealProductsValues?> hydratedOffers =
          await Future.wait(
            documents.sublist(startValueIndex, endValueIndex).map((doc) async {
              if (isThereAnyError) return null;

              try {
                final Map<String, dynamic> docFields = doc['fields'];
                final Map<String, dynamic> normalMapValues = docFields.map(
                  (String k, v) =>
                      MapEntry(k.toString(), fromFirestoreValue(v)),
                );
                final OfferModel offer = OfferModel.fromJson(normalMapValues);

                final List<OfferProductWithRealProductsValues?> realProducts =
                    await Future.wait(
                      offer.offerProducts.map((op) async {
                        if (isThereAnyError) return null;

                        try {
                          final ProductModel product = await _fetchProduct(
                            accessToken: accessToken,
                            partition:
                                op.productAddressHeadersEntity.productPartition,
                            brand: op.productAddressHeadersEntity.productBrand,
                            category:
                                op.productAddressHeadersEntity.productCategory,
                            productId: op.productAddressHeadersEntity.productId,
                            cancelToken: cancelToken,
                          );

                          return OfferProductWithRealProductsValues(
                            offerProduct: product.copyWith(
                              productSpecifies: op.productSpecifies,
                              productAdditions: op.productAdditions,
                            ),
                            offerProductOfferPieces: op.offerProductOfferPieces,
                          );
                        } on Exception catch (e) {
                          final failure = FailureMapper.fromException(e);
                          isThereAnyError = true;
                          firstFailure ??= failure;
                          return null;
                        }
                      }),
                    );

                if (isThereAnyError) return null;

                final cleanedProducts = realProducts
                    .whereType<OfferProductWithRealProductsValues>()
                    .toList();

                return OfferWithRealProductsValues(
                  offerId: offer.offerId!,
                  offerProducts: cleanedProducts,
                  offerName: offer.offerName,
                  offerDescription: offer.offerDescription,
                  offerNewPrice: offer.offerNewPrice,
                  offerExpirationDate: offer.offerExpirationDate,
                  offerMaxPieces: offer.offerMaxPieces,
                  offerPartition: offer.offerPartition,
                  offerBrand: offer.offerBrand,
                  offerFullStars: offer.offerFullStars,
                  offerHalfStars: offer.offerHalfStars,
                  offerEmptyStars: offer.offerEmptyStars,
                );
              } on Exception catch (e) {
                isThereAnyError = true;
                firstFailure ??= FailureMapper.fromException(e);
                return null;
              }
            }),
          );

      if (isThereAnyError) return Left(firstFailure!);

      final finalOffers = hydratedOffers
          .whereType<OfferWithRealProductsValues>()
          .toList();

      final LoadMoreButtonStatus loadMoreButtonStatus =
          documents.length > (finalOffers.length + brandOffersListLength)
          ? ShowButton()
          : HideButton();

      return Right(
        OfferListAndLoadMoreEntity(
          offers: finalOffers,
          loadMoreButtonStatus: loadMoreButtonStatus,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
