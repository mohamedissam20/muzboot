import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class FirebaseSharedService {
  final DioHelper dioHelper;

  const FirebaseSharedService({required this.dioHelper});

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
  }) async {
    final data = await image.readAsBytes();

    try {
      final Either<Failure, Response> result = await dioHelper.post(
        url:
            "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
        options: Options(
          headers: {
            "Content-Type":
                lookupMimeType(image.path) ?? "application/octet-stream",
            "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}',
          },
        ),
        data: Stream.fromIterable([data]),
        cancelToken: cancelToken,
        accessToken: NoAccessToken(),
      );

      return result.fold((failure) => Left(failure), (response) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          final url =
              "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
          return Right(url);
        }
        return Left(UnknownFailure("$response"));
      });
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<ProductModel?> fetchProduct({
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

    return result.fold(
      (Failure failure) {
        if (failure.isRetryable) {
          throw FailureMapper.toException(failure);
        }
        return null;
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        return ProductModel.fromJson(normalMapValues);
      },
    );
  }

  Future<OfferWithRealProductsValues?> fetchOffer({
    required String partition,
    required String brand,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/$brand/${ServerEndPoints.offersCollection}/$offerId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        if (failure.isRetryable) {
          throw FailureMapper.toException(failure);
        }
        return null;
      },
      (Response response) async {
        final Map<String, dynamic> fields = response.data['fields'];
        final offer = OfferModel.fromJson(
          fields.map(
            (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
          ),
        );

        final List<OfferProductWithRealProductsValues?> realProducts =
            await Future.wait(
              offer.offerProducts.map((op) async {
                final CancelToken ct = CancelToken();
                final ProductModel? product = await fetchProduct(
                  partition: op.productAddressHeadersEntity.productPartition,
                  brand: op.productAddressHeadersEntity.productBrand,
                  category: op.productAddressHeadersEntity.productCategory,
                  productId: op.productAddressHeadersEntity.productId,
                  cancelToken: ct,
                );

                if (product == null) return null;

                return OfferProductWithRealProductsValues(
                  offerProduct: product.copyWith(
                    productSpecifies: op.productSpecifies,
                    productAdditions: op.productAdditions,
                  ),
                  offerProductOfferPieces: op.offerProductOfferPieces,
                );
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
      },
    );
  }
}
