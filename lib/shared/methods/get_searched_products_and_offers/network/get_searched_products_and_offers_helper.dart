import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

class GetSearchedProductsAndOffersHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetSearchedProductsAndOffersHelper({required this.dio});

  Future<List<ProductModel>> _searchProducts({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      options: accessToken == null
          ? null
          : Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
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

    return result.data.where((e) => e["document"] != null).map<ProductModel>((
      e,
    ) {
      final fields = e["document"]["fields"] as Map<String, dynamic>;
      return ProductModel.fromJson(
        fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
      );
    }).toList();
  }

  Future<List<OfferModel>> _searchOffers({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.post(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      options: accessToken == null
          ? null
          : Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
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

    return result.data.where((e) => e["document"] != null).map<OfferModel>((e) {
      final fields = e["document"]["fields"] as Map<String, dynamic>;
      return OfferModel.fromJson(
        fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
      );
    }).toList();
  }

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
          : Options(
              headers: {"Authorization": 'Bearer $accessToken'},
            ),
      cancelToken: cancelToken,
    );

    final fields = result.data["fields"] as Map<String, dynamic>;
    return ProductModel.fromJson(
      fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
    );
  }

  Future<Either<Failure, List<RealValuesAbstractClass>>> search({
    required String? accessToken,
    required String searchText,
    required CancelToken cancelToken,
    required bool isUserApp,
  }) async {
    bool isThereAnyError = false;
    Failure? firstFailure;

    try {
      final results = await Future.wait([
        _searchProducts(
          accessToken: accessToken,
          searchText: searchText,
          cancelToken: cancelToken,
        ),
        if (isUserApp == true)
          _searchOffers(
            accessToken: accessToken,
            searchText: searchText,
            cancelToken: cancelToken,
          ),
      ]);

      if (cancelToken.isCancelled) return const Right([]);

      final List<ProductModel> products = results[0] as List<ProductModel>;
      final List<OfferModel> offers =
          isUserApp ? results[1] as List<OfferModel> : [];

      // --- Map products → ProductWithRealValues (already fully hydrated) ---
      final List<RealValuesAbstractClass> productItems =
          products.map((p) => ProductWithRealValues(productEntity: p)).toList();

      // --- Map offers → OfferWithRealProductsValues (need nested fetch) ---
      final List<RealValuesAbstractClass?> offerItems = await Future.wait(
        offers.map((offer) async {
          if (isThereAnyError) return null;

          final List<OfferProductWithRealProductsValues?> realProducts =
              await Future.wait(
            offer.offerProducts.map((op) async {
              if (isThereAnyError) return null;

              try {
                final CancelToken ct = CancelToken();

                final ProductModel product = await _fetchProduct(
                  accessToken: accessToken,
                  partition: op.productAddressHeadersEntity.productPartition,
                  brand: op.productAddressHeadersEntity.productBrand,
                  category: op.productAddressHeadersEntity.productCategory,
                  productId: op.productAddressHeadersEntity.productId,
                  cancelToken: ct,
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
                if (failure is DocumentNotFoundFailure) return null;
                isThereAnyError = true;
                firstFailure ??= failure;
                return null;
              }
            }),
          );

          if (isThereAnyError) return null;

          final cleanedProducts =
              realProducts.whereType<OfferProductWithRealProductsValues>().toList();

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
        }),
      );

      if (isThereAnyError) return Left(firstFailure!);

      final List<RealValuesAbstractClass> all = [
        ...productItems,
        ...offerItems.whereType<RealValuesAbstractClass>(),
      ];

      return Right(all);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
