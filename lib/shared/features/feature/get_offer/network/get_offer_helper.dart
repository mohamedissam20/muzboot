import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/offer/offer_address_headers_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_model.dart';

import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_model.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_entity.dart';

class GetOfferHelper with FromFirestoreValueMixin {
  final Dio dio;
  GetOfferHelper({required this.dio});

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
            : Options(
                headers: {
                  "Authorization": 'Bearer $accessToken',
                },
              ),
        cancelToken: cancelToken,
      );

      final Map<String, dynamic> fields = result.data['fields'];
      final offer = OfferModel.fromJson(
        fields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        ),
      );

      final List<OfferProductWithRealProductsValues?> realProducts =
          await Future.wait(
        offer.offerProducts.map((op) async {
          try {
            final productResponse = await dio.get(
              "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${op.productAddressHeadersEntity.productPartition}/${ServerEndPoints.brandsCollection}/${op.productAddressHeadersEntity.productBrand}/${ServerEndPoints.categoriesCollection}/${op.productAddressHeadersEntity.productCategory}/${ServerEndPoints.productsCollection}/${op.productAddressHeadersEntity.productId}",
              options: accessToken == null
                  ? null
                  : Options(
                      headers: {"Authorization": 'Bearer $accessToken'},
                    ),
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

      final cleanedProducts =
          realProducts.whereType<OfferProductWithRealProductsValues>().toList();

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
}

