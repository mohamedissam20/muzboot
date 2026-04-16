import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/banner/banner_model.dart';
import 'package:shopping/shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_model.dart';

class HomeHelper with FromFirestoreValueMixin {
  final Dio dio;
  HomeHelper({required this.dio});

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
      fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
    );
  }

  Future<OfferWithRealProductsValues> _fetchOffer({
    required String? accessToken,
    required OfferAddressHeadersEntity header,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.get(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${header.offerPartition}/${ServerEndPoints.brandsCollection}/${header.offerBrand}/${ServerEndPoints.offersCollection}/${header.offerId}",
      options: accessToken == null
          ? null
          : Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
    );

    final Map<String, dynamic> fields = result.data['fields'];
    final offer = OfferModel.fromJson(
      fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
    );

    final List<OfferProductWithRealProductsValues?>
    realProducts = await Future.wait(
      offer.offerProducts.map((op) async {
        try {
          final CancelToken ct = CancelToken();
          final product = await _fetchProduct(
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
        } on Exception catch (_) {
          return null; // Skip products that fail to fetch due to deletion etc.
        }
      }),
    );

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
  }

  Future<Either<Failure, List<BannersWithRealOfferValues>>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    bool isThereAnyError = false;
    Failure? firstFailure;

    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.bannersCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      final List banners = result.data["documents"] ?? [];

      final List<BannerModel> initialBanners = banners.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        return BannerModel.fromJson(normalMapValues);
      }).toList();

      final List<BannersWithRealOfferValues?> finalBanners = await Future.wait(
        initialBanners.map((banner) async {
          if (isThereAnyError) return null;
          try {
            final CancelToken ct = CancelToken();
            final offerWithReal = await _fetchOffer(
              accessToken: accessToken,
              header: banner.bannerOffer,
              cancelToken: ct,
            );
            return BannersWithRealOfferValues(
              bannerImage: banner.bannerImage,
              bannerOffer: offerWithReal,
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

      if (isThereAnyError) return Left(firstFailure!);

      return Right(
        finalBanners.whereType<BannersWithRealOfferValues>().toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, List<PartitionModel>>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List partitions = result.data["documents"] ?? [];

      List<PartitionModel> finalPartitions = partitions.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        return PartitionModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalPartitions);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, List<RealValuesAbstractClass>>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {
    bool isThereAnyError = false;
    Failure? firstFailure;

    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.topRatedCollection}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      final List topRated = result.data["documents"] ?? [];

      final List<dynamic> headersList = topRated.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        if (normalMapValues[AppConstants
                .isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] ==
            true) {
          return OfferAddressHeadersModel.fromJson(normalMapValues);
        } else {
          return ProductAddressHeadersModel.fromJson(normalMapValues);
        }
      }).toList();

      final List<RealValuesAbstractClass?> realTopRatedItems =
          await Future.wait(
            headersList.map((header) async {
              if (isThereAnyError) return null;
              try {
                final CancelToken ct = CancelToken();

                if (header is ProductAddressHeadersEntity) {
                  final productModel = await _fetchProduct(
                    accessToken: accessToken,
                    partition: header.productPartition,
                    brand: header.productBrand,
                    category: header.productCategory,
                    productId: header.productId,
                    cancelToken: ct,
                  );
                  return ProductWithRealValues(productEntity: productModel);
                } else if (header is OfferAddressHeadersEntity) {
                  return await _fetchOffer(
                    accessToken: accessToken,
                    header: header,
                    cancelToken: ct,
                  );
                }
                return null;
              } on Exception catch (e) {
                final failure = FailureMapper.fromException(e);
                if (failure is DocumentNotFoundFailure) return null;
                isThereAnyError = true;
                firstFailure ??= failure;
                return null;
              }
            }),
          );

      if (isThereAnyError) return Left(firstFailure!);

      return Right(
        realTopRatedItems.whereType<RealValuesAbstractClass>().toList(),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
