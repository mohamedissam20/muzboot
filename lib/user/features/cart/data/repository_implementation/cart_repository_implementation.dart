import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/failures/custom_failures/custom_failures.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/cart_offer_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/cart_product_model.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/cart_offer_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_with_real_values.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';

class CartRepositoryImplementation implements CartRepositoryAbstraction {
  final CartRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;
  const CartRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, List>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    // --- Step 1: Fetch raw cart items from Firestore ---
    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .getCartItems(userId: userId, cancelToken: cancelToken);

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

        final List<Either<AppError, CartItemWithRealValuesAbstractClass>>
        hydratedItems = await Future.wait(
          rawCartItems.map((cartItem) async {
            if (cartItem is CartProductModel) {
              final product = await sharedRepositoryImplementationMethods
                  .fetchProduct(
                    partition: cartItem.productAddressHeaders.productPartition,
                    brand: cartItem.productAddressHeaders.productBrand,
                    category: cartItem.productAddressHeaders.productCategory,
                    productId: cartItem.productAddressHeaders.productId,
                    cancelToken: cancelToken,
                  );

              return product.fold(
                (failure) => Left(
                  FetchProductFailure(
                    productId: cartItem.productAddressHeaders.productId,
                  ),
                ),
                (product) => Right(
                  CartProductWithRealValues(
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
                ),
              );
            } else {
              final cartOffer = cartItem as CartOfferModel;
              final offerResult = await sharedRepositoryImplementationMethods
                  .fetchOffer(
                    partition: cartOffer.offerAddressHeaders.offerPartition,
                    brand: cartOffer.offerAddressHeaders.offerBrand,
                    offerId: cartOffer.offerAddressHeaders.offerId,
                    cancelToken: cancelToken,
                  );

              return offerResult.fold(
                (failure) => Left(failure),
                (offer) => Right(
                  CartOfferWithRealProductValues(
                    cartOfferEntity: CartOfferEntity(
                      offerAddressHeaders: cartOffer.offerAddressHeaders,
                      offerProducts: cartOffer.offerProducts,
                      itemQuantity: cartOffer.itemQuantity,
                      itemNotes: cartOffer.itemNotes,
                      cartItemId: cartOffer.cartItemId,
                    ),
                    offerWithRealProductsValues: offer,
                  ),
                ),
              );
            }
          }),
        );

        final List<ProductWithRealValues> finalProducts = [];
        final List<FetchProductFailure> finalProductFailures = [];
        final List<OfferWithRealProductsValues> finalOffers = [];
        final List<FetchOfferFailure> finalOfferFailures = [];

        for (final element in hydratedItems) {
          if (element.isRight()) {
            final res = element.getOrElse(() => throw Exception());
            if (res is CartProductWithRealValues) {
              finalProducts.add(res as ProductWithRealValues);
            } else if (res is OfferWithRealProductsValues) {
              finalOffers.add(res as OfferWithRealProductsValues);
            }
          } else {
            final failure = element.swap().getOrElse(() => throw Exception());
            if (failure is FetchProductFailure) {
              finalProductFailures.add(failure);
            } else if (failure is FetchOfferFailure) {
              finalOfferFailures.add(failure);
            } else {
              return Left(failure);
            }
          }
        }

        final List all = [
          ...finalProducts,
          ...finalOffers,
          ...finalProductFailures,
          ...finalOfferFailures,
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
    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .removeItemFromCart(
          userId: userId,
          itemId: itemId,
          cancelToken: cancelToken,
        );

    return result.fold((failure) => Left(failure), (response) => Right(unit));
  }
}
