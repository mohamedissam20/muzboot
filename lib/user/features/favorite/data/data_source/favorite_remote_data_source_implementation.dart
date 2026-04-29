import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/favorite/data/data_source/favorite_remote_data_source_abstraction.dart';

import '../../../../core/failures/failure_mapper.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../../../../core/features/item/data/models/offers_models/offer_address_headers_model.dart';
import '../../../../core/features/item/data/models/product_models/product_address_headers_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';

class FavoriteRemoteDataSourceImplementation
    implements FavoriteRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;

  const FavoriteRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  @override
  Future<Either<AppError, Unit>> deleteFakeLike({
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

    final Either<AppError, Response> result = await dioHelper.deleteAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.likesCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        return Right(unit);
      },
    );
  }

  @override
  Future<Either<AppError, OfferWithRealProductsValues>> getOffer({
    required OfferAddressHeadersModel offerAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${offerAddressHeadersModel.offerPartition}/${ServerEndPoints.brandsCollection}/${offerAddressHeadersModel.offerBrand}/${ServerEndPoints.offersCollection}/${offerAddressHeadersModel.offerId}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) async {
        final Map<String, dynamic> fields = response.data['fields'];
        final offer = OfferModel.fromJson(
          fields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
          ),
        );

        final List<OfferProductWithRealProductsValues?>
        realProducts = await Future.wait(
          offer.offerProducts.map((op) async {
            final Either<AppError, Response>
            productResponse = await dioHelper.getAppError(
              url:
                  "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${op.productAddressHeadersEntity.productPartition}/${ServerEndPoints.brandsCollection}/${op.productAddressHeadersEntity.productBrand}/${ServerEndPoints.categoriesCollection}/${op.productAddressHeadersEntity.productCategory}/${ServerEndPoints.productsCollection}/${op.productAddressHeadersEntity.productId}",
              accessToken: UserAccessToken(),
              cancelToken: cancelToken,
            );

            return productResponse.fold(
              (AppError failure) => null,
              (Response productResponse) {
                final Map<String, dynamic> productFields =
                    productResponse.data["fields"];
                final product = ProductModel.fromJson(
                  productFields.map(
                    (String k, v) => MapEntry(
                      k.toString(),
                      FirestoreMapper.fromFirestoreValue(v),
                    ),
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
              },
            );
          }),
        );

        final cleanedProducts = realProducts
            .whereType<OfferProductWithRealProductsValues>()
            .toList();

        return Right(OfferWithRealProductsValues(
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
        ));
      },
    );
  }

  @override
  Future<Either<AppError, ProductWithRealValues>> getProduct({
    required ProductAddressHeadersModel productAddressHeadersModel,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${productAddressHeadersModel.productPartition}/${ServerEndPoints.brandsCollection}/${productAddressHeadersModel.productBrand}/${ServerEndPoints.categoriesCollection}/${productAddressHeadersModel.productCategory}/${ServerEndPoints.productsCollection}/${productAddressHeadersModel.productId}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
        final Map<String, dynamic> fields = response.data["fields"];

        return Right(ProductWithRealValues(
          productEntity: ProductModel.fromJson(
            fields.map(
              (String k, v) =>
                  MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
            ),
          ),
        ));
      },
    );
  }
}
