import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/error/app_error.dart';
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

  Future<Either<AppError, String>> uploadImage({required String fullPath, required File image, required CancelToken cancelToken}) async {
    final data = await image.readAsBytes();
    final Either<AppError, Response> result = await dioHelper.postAppError(
      url: "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
      options: Options(headers: {"Content-Type": lookupMimeType(image.path) ?? "application/octet-stream", "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}'}),
      data: Stream.fromIterable([data]),
      cancelToken: cancelToken,
      accessToken: NoAccessToken(),
    );

    return result.fold((failure) => Left(failure), (response) {
      final url = "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
      return Right(url);
    });
  }

  Future<Either<AppError, ProductModel>> fetchProduct({required String partition, required String brand, required String category, required String productId, required CancelToken cancelToken}) async {
    final result = await dioHelper.getAppError(url: "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId", accessToken: UserAccessToken(), cancelToken: cancelToken);

    return result.fold(
      (AppError failure) {
        return Left(failure);
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map((k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)));
        return Right(ProductModel.fromJson(normalMapValues));
      },
    );
  }

  Future<Either<FetchOfferFailure, OfferWithRealProductsValues>> fetchOffer({required String partition, required String brand, required String offerId, required CancelToken cancelToken}) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(url: "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/$brand/${ServerEndPoints.offersCollection}/$offerId", accessToken: UserAccessToken(), cancelToken: cancelToken);

    return result.fold(
      (AppError failure) {
        return Left(FetchOfferFailure(appError: failure, failureType: OfferFailure()));
      },
      (Response response) async {
        final Map<String, dynamic> fields = response.data['fields'];
        final offer = OfferModel.fromJson(fields.map((k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v))));

        final List<Either<FetchOfferFailure, OfferProductWithRealProductsValues>> realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final Either<AppError, ProductModel> product = await fetchProduct(partition: op.productAddressHeadersEntity.productPartition, brand: op.productAddressHeadersEntity.productBrand, category: op.productAddressHeadersEntity.productCategory, productId: op.productAddressHeadersEntity.productId, cancelToken: cancelToken);

            if (product.isLeft()) {
              final AppError failure = product.swap().getOrElse(() => throw Exception());
              return Left(
                FetchOfferFailure(
                  appError: failure,
                  failureType: OfferProductFailure(productId: op.productAddressHeadersEntity.productId),
                ),
              );
            }

            final ProductModel productResult = product.getOrElse(() => throw Exception());

            return Right(
              OfferProductWithRealProductsValues(
                offerProduct: productResult.copyWith(productSpecifies: op.productSpecifies, productAdditions: op.productAdditions),
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }),
        );

        final List<OfferProductWithRealProductsValues> cleanedProducts = [];

        for (final realProduct in realProducts) {
          if (realProduct.isLeft()) {
            final FetchOfferFailure failure = realProduct.swap().getOrElse(() => throw Exception());
            final AppError appError = failure.appError;
            final OfferProductFailure failureType = failure.failureType as OfferProductFailure;
            return Left(
              FetchOfferFailure(
                appError: appError,
                failureType: OfferProductFailure(productId: failureType.productId),
              ),
            );
          } else {
            cleanedProducts.add(realProduct.getOrElse(() => throw Exception()));
          }
        }

        return Right(
          OfferWithRealProductsValues(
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
          ),
        );
      },
    );
  }
}

class FetchOfferFailure {
  final AppError appError;
  final FailureType failureType;

  const FetchOfferFailure({required this.appError, required this.failureType});
}

abstract class FailureType {}

class OfferFailure extends FailureType {}

class OfferProductFailure extends FailureType {
  final String productId;

  OfferProductFailure({required this.productId});
}
