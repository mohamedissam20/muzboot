import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/searched_products_and_offers/data/data_source/get_searched_products_and_offers_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class GetSearchedProductsAndOffersRemoteDataSourceImplementation
    implements GetSearchedProductsAndOffersRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedHelper firebaseSharedHelper;

  const GetSearchedProductsAndOffersRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedHelper,
  });

  Future<Either<AppError, List<ProductModel>>> _searchProducts({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.postAppError(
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

    return result.fold((failure) => Left(FailureMapper.fromObject(failure)), (
      response,
    ) {
      final List data = (response.data is List) ? response.data : [];
      return Right(
        data.where((e) => e["document"] != null).map<ProductModel>((e) {
          final fields = e["document"]["fields"] as Map<String, dynamic>;
          final normalMapValues = fields.map(
            (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
          );
          return ProductModel.fromJson(normalMapValues);
        }).toList(),
      );
    });
  }

  Future<Either<AppError, List<OfferModel>>> _searchOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final result = await dioHelper.postAppError(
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

    return result.fold((failure) => Left(FailureMapper.fromObject(failure)), (
      response,
    ) {
      final List data = (response.data is List) ? response.data : [];
      return Right(
        data.where((e) => e["document"] != null).map<OfferModel>((e) {
          final fields = e["document"]["fields"] as Map<String, dynamic>;
          final normalMapValues = fields.map(
            (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
          );
          return OfferModel.fromJson(normalMapValues);
        }).toList(),
      );
    });
  }

  @override
  Future<Either<AppError, List<RealValuesAbstractClass>>>
  getSearchedProductsAndOffers({
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final results = await Future.wait([
      _searchProducts(searchText: searchText, cancelToken: cancelToken),
      _searchOffers(searchText: searchText, cancelToken: cancelToken),
    ]);

    if (cancelToken.isCancelled) return Right([]);

    final productsEither = results[0] as Either<AppError, List<ProductModel>>;
    final offersEither = results[1] as Either<AppError, List<OfferModel>>;

    if (productsEither.isLeft()) {
      final AppError failure = productsEither.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(FailureMapper.fromObject(failure));
    }

    if (offersEither.isLeft()) {
      final AppError failure = offersEither.swap().getOrElse(
        () => throw Exception(),
      );
      return Left(FailureMapper.fromObject(failure));
    }

    final List<ProductModel> products = productsEither.getOrElse(
      () => throw Exception(),
    );
    final List<OfferModel> offers = offersEither.getOrElse(
      () => throw Exception(),
    );

    // --- Map products → ProductWithRealValues ---
    final List<RealValuesAbstractClass> productItems = products
        .map((p) => ProductWithRealValues(productEntity: p))
        .toList();

    final List<RealValuesAbstractClass?> offerItems = await Future.wait(
      offers.map((offer) async {
        final List<Either<AppError, OfferProductWithRealProductsValues>>
        realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final productResult = await firebaseSharedHelper.fetchProduct(
              partition: op.productAddressHeadersEntity.productPartition,
              brand: op.productAddressHeadersEntity.productBrand,
              category: op.productAddressHeadersEntity.productCategory,
              productId: op.productAddressHeadersEntity.productId,
              cancelToken: cancelToken,
            );

            if (productResult.isLeft()) {
              final AppError failure = productResult.swap().getOrElse(
                () => throw Exception(),
              );
              return Left(failure);
            }

            final ProductModel product = productResult.getOrElse(
              () => throw Exception(),
            );

            return Right(
              OfferProductWithRealProductsValues(
                offerProduct: product.copyWith(
                  productSpecifies: op.productSpecifies,
                  productAdditions: op.productAdditions,
                ),
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }),
        );

        final List<OfferProductWithRealProductsValues> cleanedProducts = [];

        for (final realProduct in realProducts) {
          if (realProduct.isLeft()) {
            return null;
          } else {
            cleanedProducts.add(realProduct.getOrElse(() => throw Exception()));
          }
        }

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

    final List<RealValuesAbstractClass> all = [
      ...productItems,
      ...offerItems.whereType<RealValuesAbstractClass>(),
    ];

    return Right(all);
  }
}
