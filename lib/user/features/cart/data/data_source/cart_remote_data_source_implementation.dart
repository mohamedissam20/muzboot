import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';

import '../../../../core/failures/failure_abstract_class.dart';
import '../../../../core/failures/failure_mapper.dart';

class CartRemoteDataSourceImplementation
    implements CartRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;
  const CartRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  @override
  Future<List<CartItemWithRealValuesAbstractClass>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    // --- Step 1: Fetch raw cart items from Firestore ---
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) {
        throw FailureMapper.toException(failure);
      },
      (response) async {
        List cartItems = response.data["documents"] ?? [];

        List<CartItem> rawCartItems = cartItems.map((cartItem) {
          final Map<String, dynamic> docFields = cartItem['fields'];
          final Map<String, dynamic> normalMapValues = docFields.map(
            (String k, v) =>
                MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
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
              final ProductModel? product = await firebaseSharedService
                  .fetchProduct(
                    partition: cartItem.productAddressHeaders.productPartition,
                    brand: cartItem.productAddressHeaders.productBrand,
                    category: cartItem.productAddressHeaders.productCategory,
                    productId: cartItem.productAddressHeaders.productId,
                    cancelToken: cancelToken,
                  );

              if (product == null) return null;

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
            } else {
              final cartOffer = cartItem as CartOfferModel;
              final Either<Failure, Response> offerResult = await dioHelper.get(
                url:
                    "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/${cartOffer.offerAddressHeaders.offerPartition}/${ServerEndPoints.brandsCollection}/${cartOffer.offerAddressHeaders.offerBrand}/${ServerEndPoints.offersCollection}/${cartOffer.offerAddressHeaders.offerId}",
                accessToken: UserAccessToken(),
                cancelToken: cancelToken,
              );

              return offerResult.fold(
                (Failure failure) => throw FailureMapper.toException(failure),
                (Response response) async {
                  final Map<String, dynamic> offerFields =
                      response.data['fields'];
                  final offer = OfferModel.fromJson(
                    offerFields.map(
                      (String k, v) => MapEntry(
                        k.toString(),
                        FirestoreMapper.fromFirestoreValue(v),
                      ),
                    ),
                  );

                  // Fetch each product inside the offer
                  final List<OfferProductWithRealProductsValues?> realProducts =
                      await Future.wait(
                        offer.offerProducts.map((op) async {
                          final ProductModel?
                          product = await firebaseSharedService.fetchProduct(
                            partition:
                                op.productAddressHeadersEntity.productPartition,
                            brand: op.productAddressHeadersEntity.productBrand,
                            category:
                                op.productAddressHeadersEntity.productCategory,
                            productId: op.productAddressHeadersEntity.productId,
                            cancelToken: cancelToken,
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
                },
              );
            }
          }),
        );

        final List<CartItemWithRealValuesAbstractClass> all = [
          ...hydratedItems.whereType<CartItemWithRealValuesAbstractClass>(),
        ];

        return all;
      },
    );
  }

  @override
  Future<Unit> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.delete(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => throw FailureMapper.toException(failure),
      (response) => unit,
    );
  }
}
