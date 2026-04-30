import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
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

class CartRemoteDataSourceImplementation
    implements CartRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final FirebaseSharedService firebaseSharedService;
  const CartRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.firebaseSharedService,
  });

  @override
  Future<Either<AppError, List<CartItemWithRealValuesAbstractClass>>>
  getCartItems({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    // --- Step 1: Fetch raw cart items from Firestore ---
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) {
        return Left(failure);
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
        final List<CartItemWithRealValuesAbstractClass?> hydratedItems =
            await Future.wait(
              rawCartItems.map((cartItem) async {
                if (cartItem is CartProductModel) {
                  final Either<AppError, ProductModel>
                  product = await firebaseSharedService.fetchProduct(
                    partition: cartItem.productAddressHeaders.productPartition,
                    brand: cartItem.productAddressHeaders.productBrand,
                    category: cartItem.productAddressHeaders.productCategory,
                    productId: cartItem.productAddressHeaders.productId,
                    cancelToken: cancelToken,
                  );

                  return product.fold(
                    (failure) => null,
                    (product) => CartProductWithRealValues(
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
                    ),
                  );
                } else {
                  final cartOffer = cartItem as CartOfferModel;
                  final Either<FetchOfferFailure, OfferWithRealProductsValues>
                  offerResult = await firebaseSharedService.fetchOffer(
                    partition: cartOffer.offerAddressHeaders.offerPartition,
                    brand: cartOffer.offerAddressHeaders.offerBrand,
                    offerId: cartOffer.offerAddressHeaders.offerId,
                    cancelToken: cancelToken,
                  );

                  return offerResult.fold(
                    (failure) => null,
                    (offer) => CartOfferWithRealProductValues(
                      cartOfferEntity: CartOfferEntity(
                        offerAddressHeaders: cartOffer.offerAddressHeaders,
                        offerProducts: cartOffer.offerProducts,
                        itemQuantity: cartOffer.itemQuantity,
                        itemNotes: cartOffer.itemNotes,
                        cartItemId: cartOffer.cartItemId,
                      ),
                      offerWithRealProductsValues: offer,
                    ),
                  );
                }
              }),
            );

        final List<CartItemWithRealValuesAbstractClass> all = [
          ...hydratedItems.whereType<CartItemWithRealValuesAbstractClass>(),
        ];

        return Right(all);
      },
    );
  }

  @override
  Future<Either<AppError, Unit>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.deleteAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => Left(failure), (response) => Right(unit));
  }
}
