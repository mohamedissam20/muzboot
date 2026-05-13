import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

class SharedRepositoryImplementationMethods {
  final FirebaseSharedHelper firebaseSharedHelper;

  SharedRepositoryImplementationMethods({required this.firebaseSharedHelper});

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
  }) async {
    final Uint8List data = await image.readAsBytes();
    final Either<Failure, Response> result = await firebaseSharedHelper
        .uploadImage(
          fullPath: fullPath,
          image: image,
          cancelToken: cancelToken,
          data: data,
        );

    return result.fold((failure) => Left(failure), (response) {
      final url =
          "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
      return Right(url);
    });
  }

  Future<Either<Failure, ProductModel>> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await firebaseSharedHelper.fetchProduct(
      partition: partition,
      brand: brand,
      category: category,
      productId: productId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        return Left(failure);
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
        );
        return Right(ProductModel.fromJson(normalMapValues));
      },
    );
  }

  Future<Either<Failure, OfferWithRealProductsValues>> fetchOffer({
    required String partition,
    required String brand,
    required String offerId,
    required CancelToken cancelToken,
  }) async {
    final result = await firebaseSharedHelper.fetchOffer(
      partition: partition,
      brand: brand,
      offerId: offerId,
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        return Left(failure);
      },
      (Response response) async {
        final Map<String, dynamic> fields = response.data['fields'];
        final offer = OfferModel.fromJson(
          fields.map(
            (k, v) => MapEntry(k, FirestoreMapper.fromFirestoreValue(v)),
          ),
        );

        final List<Either<Failure, OfferProductWithRealProductsValues>>
        realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final Either<Failure, ProductModel> product = await fetchProduct(
              partition: op.productAddressHeadersEntity.productPartition,
              brand: op.productAddressHeadersEntity.productBrand,
              category: op.productAddressHeadersEntity.productCategory,
              productId: op.productAddressHeadersEntity.productId,
              cancelToken: cancelToken,
            );

            if (product.isLeft()) {
              return Left(FetchOfferProductFailure(offerProductEntity: op));
            }

            final ProductModel productResult = product.getOrElse(
              () => throw Exception(),
            );

            return Right(
              OfferProductWithRealProductsValues(
                offerProduct: productResult.copyWith(
                  productSpecifies: op.productSpecifies,
                  productAdditions: op.productAdditions,
                ),
                offerProductOfferPieces: op.offerProductOfferPieces,
              ),
            );
          }),
        );

        final List<FetchOfferProductFailure> failedProducts = realProducts
            .where((e) => e.isLeft())
            .map((e) => e.swap().getOrElse(() => throw Exception()))
            .whereType<FetchOfferProductFailure>()
            .toList();

        if (failedProducts.isNotEmpty) {
          return Left(
            FetchOfferFailure(
              failedFetchOfferProductFailures: failedProducts,
              offerEntity: offer,
            ),
          );
        }

        final List<OfferProductWithRealProductsValues> cleanedProducts =
            realProducts
                .where((e) => e.isRight())
                .map((element) => element.getOrElse(() => throw Exception()))
                .toList();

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
