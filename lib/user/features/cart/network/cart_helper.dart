import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

import '../../../../shared/app_constants.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';

class CartHelper with FromFirestoreValueMixin {
  final Dio dio;
  CartHelper({required this.dio});

  Future<Either<Failure, List<CartItemWithRealValuesAbstractClass>>>
  getCartItems({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    bool isThereAnyError = false;
    Failure? firstFailure;

    try {
      // --- Step 1: Fetch raw cart items from Firestore ---
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      List cartItems = result.data["documents"] ?? [];

      List<CartItem> rawCartItems = cartItems.map((cartItem) {
        final Map<String, dynamic> docFields = cartItem['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)),
        );
        if (normalMapValues[AppConstants
                .isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] ==
            true) {
          return CartOfferModel.fromJson(normalMapValues);
        } else {
          return CartProductModel.fromJson(normalMapValues);
        }
      }).toList();

      // --- Step 2: Hydrate each cart item with real values ---
      final List<CartItemWithRealValuesAbstractClass?>
      hydratedItems = await Future.wait(
        rawCartItems.map((cartItem) async {
          if (cartItem is CartProductModel) {
            if (isThereAnyError) return null;

            try {
              final ProductModel product = await _fetchProduct(
                accessToken: accessToken,
                partition: cartItem.productAddressHeaders.productPartition,
                brand: cartItem.productAddressHeaders.productBrand,
                category: cartItem.productAddressHeaders.productCategory,
                productId: cartItem.productAddressHeaders.productId,
                cancelToken: cancelToken,
              );

              return CartProductWithRealValues(
                cartProductEntity: CartProductEntity(
                  productAddressHeaders: cartItem.productAddressHeaders,
                  productSpecifies: cartItem.productSpecifies,
                  productAdditions: cartItem.productAdditions,
                  itemQuantity: cartItem.itemQuantity,
                  itemNotes: cartItem.itemNotes,
                  cartItemId: cartItem.cartItemId,
                ),
                productWithRealValues: ProductWithRealValues(
                  productEntity: product,
                ),
              );
            } on Exception catch (e) {
              final failure = FailureMapper.fromException(e);
              if (failure is DocumentNotFoundFailure) return null;
              isThereAnyError = true;
              firstFailure ??= failure;
              return null;
            }
          } else {
            final cartOffer = cartItem as CartOfferModel;
            if (isThereAnyError) return null;

            try {
              // Fetch the offer document
              final Response offerResult = await dio.get(
                "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${cartOffer.offerAddressHeaders.offerPartition}/${ServerEndPoints.brandsCollection}/${cartOffer.offerAddressHeaders.offerBrand}/${ServerEndPoints.offersCollection}/${cartOffer.offerAddressHeaders.offerId}",
                options: Options(
                  headers: {"Authorization": 'Bearer $accessToken'},
                ),
                cancelToken: cancelToken,
              );

              final Map<String, dynamic> offerFields =
                  offerResult.data['fields'];
              final offer = OfferModel.fromJson(
                offerFields.map(
                  (String k, v) =>
                      MapEntry(k.toString(), fromFirestoreValue(v)),
                ),
              );

              // Fetch each product inside the offer
              final List<OfferProductWithRealProductsValues?> realProducts =
                  await Future.wait(
                    offer.offerProducts.map((op) async {
                      if (isThereAnyError) return null;

                      try {
                        final ProductModel product = await _fetchProduct(
                          accessToken: accessToken,
                          partition:
                              op.productAddressHeadersEntity.productPartition,
                          brand: op.productAddressHeadersEntity.productBrand,
                          category:
                              op.productAddressHeadersEntity.productCategory,
                          productId: op.productAddressHeadersEntity.productId,
                          cancelToken: cancelToken,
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

              final cleanedProducts = realProducts
                  .whereType<OfferProductWithRealProductsValues>()
                  .toList();

              return CartOfferWithRealProductValues(
                cartOfferEntity: CartOfferEntity(
                  offerAddressHeaders: cartOffer.offerAddressHeaders,
                  offerProducts: cartOffer.offerProducts,
                  itemQuantity: cartOffer.itemQuantity,
                  itemNotes: cartOffer.itemNotes,
                  cartItemId: cartOffer.cartItemId,
                ),
                offerWithRealProductsValues: OfferWithRealProductsValues(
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
              final failure = FailureMapper.fromException(e);
              if (failure is DocumentNotFoundFailure) return null;
              isThereAnyError = true;
              firstFailure ??= failure;
              return null;
            }
          }
        }),
      );

      if (isThereAnyError) return Left(firstFailure!);

      final List<CartItemWithRealValuesAbstractClass> all = [
        ...hydratedItems.whereType<CartItemWithRealValuesAbstractClass>(),
      ];

      return Right(all);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<ProductModel> _fetchProduct({
    required String accessToken,
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final Response result = await dio.get(
      "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partition/${ServerEndPoints.brandsCollection}/$brand/${ServerEndPoints.categoriesCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
      cancelToken: cancelToken,
    );

    final fields = result.data["fields"] as Map<String, dynamic>;
    return ProductModel.fromJson(
      fields.map((k, v) => MapEntry(k, fromFirestoreValue(v))),
    );
  }

  Future<Either<Failure, Unit>> removeItemFromCart({
    required String accessToken,
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.delete(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
        options: Options(headers: {"Authorization": 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
