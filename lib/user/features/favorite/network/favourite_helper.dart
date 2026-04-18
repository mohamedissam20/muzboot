import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';

import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class FavouriteHelper with FromFirestoreValueMixin {
  final Dio dio;
  FavouriteHelper({required this.dio});

  Future<Either<Failure, OfferWithRealProductsValues>> getOffer({
    required String? accessToken,
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeadersModel.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeadersModel.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeadersModel.offerId}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data['fields'];
      final offer = OfferModel.fromJson(
        fields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        ),
      );

      final List<OfferProductWithRealProductsValues?>
      realProducts = await Future.wait(
        offer.offerProducts.map((op) async {
          try {
            final productResponse = await dio.get(
              "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${op.productAddressHeadersEntity.productPartition}/${ServerEndPoints.brandsCollection}/${op.productAddressHeadersEntity.productBrand}/${ServerEndPoints.categoriesCollection}/${op.productAddressHeadersEntity.productCategory}/${ServerEndPoints.productsCollection}/${op.productAddressHeadersEntity.productId}",
              options: accessToken == null
                  ? null
                  : Options(headers: {"Authorization": 'Bearer $accessToken'}),
              cancelToken: cancelToken,
            );

            final Map<String, dynamic> productFields =
                productResponse.data["fields"];
            final product = ProductModel.fromJson(
              productFields.map(
                (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
              ),
            );

            ProductEntity updatedProduct = product.copyWith(
              productSpecifies: op.productSpecifies,
              productAdditions: op.productAdditions,
            );

            return OfferProductWithRealProductsValues(
              offerProduct: updatedProduct,
              offerProductOfferPieces: op.offerProductOfferPieces,
            );
          } catch (e) {
            return null;
          }
        }),
      );

      final cleanedProducts = realProducts
          .whereType<OfferProductWithRealProductsValues>()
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
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, ProductWithRealValues>> getProduct({
    required String? accessToken,
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    try {
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeadersModel.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeadersModel.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeadersModel.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeadersModel.productId}",
        options: accessToken == null
            ? null
            : Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data["fields"];

      return Right(
        ProductWithRealValues(
          productEntity: ProductModel.fromJson(
            fields.map(
              (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
            ),
          ),
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> deleteFakeLike({
    required String accessToken,
    required String userId,
    required AddressHeadersAbstractClass addressHeaders,
    required CancelToken cancelToken,
  }) async {
    String itemId = '';

    if (addressHeaders is ProductAddressHeadersEntity) {
      itemId = addressHeaders.productId;
    } else if (addressHeaders is OfferAddressHeadersEntity) {
      itemId = addressHeaders.offerId;
    }

    try {
      await dio.delete(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
