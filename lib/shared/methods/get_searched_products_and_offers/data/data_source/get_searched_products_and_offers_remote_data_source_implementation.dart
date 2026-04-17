import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/get_searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class GetSearchedProductsAndOffersRemoteDataSourceImplementation
    implements GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  const GetSearchedProductsAndOffersRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  Future<Either<Failure, List<ProductModel>>> _searchProducts({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.post(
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

    return result.fold((failure) => Left(failure), (response) {
      final List data = (response.data is List) ? response.data : [];
      return Right(
        data.where((e) => e["document"] != null).map<ProductModel>((e) {
          final fields = e["document"]["fields"] as Map<String, dynamic>;
          final normalMapValues = fields.map(
            (k, v) => MapEntry(k, dioHelper.fromFirestoreValue(v)),
          );
          return ProductModel.fromJson(normalMapValues);
        }).toList(),
      );
    });
  }

  Future<Either<Failure, List<OfferModel>>> _searchOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.post(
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

    return result.fold((failure) => Left(failure), (response) {
      final List data = (response.data is List) ? response.data : [];
      return Right(
        data.where((e) => e["document"] != null).map<OfferModel>((e) {
          final fields = e["document"]["fields"] as Map<String, dynamic>;
          final normalMapValues = fields.map(
            (k, v) => MapEntry(k, dioHelper.fromFirestoreValue(v)),
          );
          return OfferModel.fromJson(normalMapValues);
        }).toList(),
      );
    });
  }

  Future<Either<Failure, ProductModel>> _fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => Left(failure), (response) {
      final fields = response.data["fields"] as Map<String, dynamic>;
      final normalMapValues = fields.map(
        (k, v) => MapEntry(k, dioHelper.fromFirestoreValue(v)),
      );
      return Right(ProductModel.fromJson(normalMapValues));
    });
  }

  @override
  Future<List<RealValuesAbstractClass>> getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final results = await Future.wait([
      _searchProducts(searchText: searchText, cancelToken: cancelToken),
      _searchOffers(searchText: searchText, cancelToken: cancelToken),
    ]);

    if (cancelToken.isCancelled) return [];

    final productsEither = results[0] as Either<Failure, List<ProductModel>>;
    final offersEither = results[1] as Either<Failure, List<OfferModel>>;

    return productsEither.fold(
      (failure) => throw FailureMapper.toException(failure),
      (products) async {
        return offersEither.fold(
          (failure) => throw FailureMapper.toException(failure),
          (offers) async {
            // --- Map products → ProductWithRealValues ---
            final List<RealValuesAbstractClass> productItems = products
                .map((p) => ProductWithRealValues(productEntity: p))
                .toList();

            // --- Map offers → OfferWithRealProductsValues (nested fetch) ---
            Failure? firstHydrationFailure;

            final List<RealValuesAbstractClass?> offerItems = await Future.wait(
              offers.map((offer) async {
                if (firstHydrationFailure != null) return null;

                final List<OfferProductWithRealProductsValues?>
                realProducts = await Future.wait(
                  offer.offerProducts.map((op) async {
                    if (firstHydrationFailure != null) return null;

                    final productResult = await _fetchProduct(
                      partition:
                          op.productAddressHeadersEntity.productPartition,
                      brand: op.productAddressHeadersEntity.productBrand,
                      category: op.productAddressHeadersEntity.productCategory,
                      productId: op.productAddressHeadersEntity.productId,
                      cancelToken: cancelToken,
                    );

                    return productResult.fold(
                      (failure) {
                        if (failure is DocumentNotFoundFailure) return null;
                        firstHydrationFailure ??= failure;
                        return null;
                      },
                      (product) {
                        return OfferProductWithRealProductsValues(
                          offerProduct: product.copyWith(
                            productSpecifies: op.productSpecifies,
                            productAdditions: op.productAdditions,
                          ),
                          offerProductOfferPieces: op.offerProductOfferPieces,
                        );
                      },
                    );
                  }),
                );

                if (firstHydrationFailure != null) return null;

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
              }),
            );

            if (firstHydrationFailure != null) {
              return throw FailureMapper.toException(firstHydrationFailure!);
            }

            final List<RealValuesAbstractClass> all = [
              ...productItems,
              ...offerItems.whereType<RealValuesAbstractClass>(),
            ];

            return all;
          },
        );
      },
    );
  }
}
