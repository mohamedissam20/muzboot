import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_entity.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';

import '../../../../../shared/failures/dio_failures.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_offer_use_case.dart';
import '../../../../../shared/features/get_item/domain/use_cases/get_product_use_case.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_product_with_real_products_values.dart';
import '../../../../../shared/shared_entities_and_models/item/offer/offer_with_real_products_values.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_with_real_values.dart';
import '../../../../../shared/components/toast.dart';
import '../../domain/entities/cart_item_with_real_values.dart';

class CartCubit extends Cubit<CartStates> {
  final GetCartItemsUseCase getCartItemsUseCase;
  final GetProductUseCase getProductUseCase;
  final GetOfferUseCase getOfferUseCase;
  final RemoveItemFromCartUseCase removeItemFromCartUseCase;

  CartCubit({
    required this.getCartItemsUseCase,
    required this.getProductUseCase,
    required this.getOfferUseCase,
    required this.removeItemFromCartUseCase,
  }) : super(CartStates.initial());

  CancelToken? getCartItemsCancelToken;
  List<CancelToken> getCartProductCancelToken = [];

  void cancelGetCartProductToken() {
    for (final CancelToken cancelToken in getCartProductCancelToken) {
      cancelToken.cancel();
    }
  }

  List<CancelToken> getCartOfferCancelToken = [];

  void cancelGetCartOfferToken() {
    for (final CancelToken cancelToken in getCartOfferCancelToken) {
      cancelToken.cancel();
    }
  }

  Map<String, List<CancelToken>> getCartOfferProductsCancelToken = {};

  void cancelGetCartOfferProductsToken() {
    for (final MapEntry<String, List<CancelToken>> entry
        in getCartOfferProductsCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  CancelToken? removeItemCancelToken;

  @override
  void emit(CartStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getCartItemsCancelToken?.cancel();
    cancelGetCartProductToken();
    cancelGetCartOfferToken();
    cancelGetCartOfferProductsToken();
    removeItemCancelToken?.cancel();
    return super.close();
  }

  List<CartItemWithRealValuesAbstractClass> cartItems = [];

  Future<void> start() async {
    emit(state.copyWith(startLoading: Loading()));

    Failure? anyFailure;

    await getCartItems((f) => anyFailure ??= f);

    if (anyFailure != null) {
      return emit(
        state.copyWith(startLoading: FailureLoading(anyFailure!.message)),
      );
    }

    final Map<String, bool> isDeletingItemsMap = {
      for (final CartItemWithRealValuesAbstractClass item in cartItems)
        item is CartProductWithRealValues
                ? item.cartProductEntity.cartItemId!
                : (item as CartOfferWithRealProductValues)
                      .cartOfferEntity
                      .cartItemId!:
            false,
    };

    emit(
      state.copyWith(
        startLoading: SuccessfulLoading(),
        isDeletingItemsMap: isDeletingItemsMap,
      ),
    );
  }

  Future<void> getCartItems(void Function(Failure) setFailure) async {
    bool isThereAnyError = false;
    cartItems = [];

    getCartItemsCancelToken?.cancel();
    getCartItemsCancelToken = CancelToken();

    final gettingCartItems = await getCartItemsUseCase.call(
      accessToken: AppConstants.accessToken!,
      userId: Constants.user!.id!,
      cancelToken: getCartItemsCancelToken!,
    );

    getCartItemsCancelToken!.cancel();

    if (gettingCartItems.isLeft()) {
      final failure = gettingCartItems.swap().getOrElse(
        () => throw Exception(),
      );
      return setFailure(failure);
    } else {
      final List<CartItem> cartItemsResult = gettingCartItems.getOrElse(
        () => throw Exception(),
      );

      final List<CartItemWithRealValuesAbstractClass?> realCartItems =
          await Future.wait(
            cartItemsResult.map((cartItem) async {
              if (cartItem is CartProductEntity) {
                if (isThereAnyError) return null;

                final CancelToken ct = CancelToken();
                getCartProductCancelToken.add(ct);

                final res = await getProductUseCase.call(
                  accessToken: AppConstants.accessToken,
                  productAddressHeadersEntity: cartItem.productAddressHeaders,
                  cancelToken: ct,
                );

                if (res.isLeft()) {
                  final failure = res.swap().getOrElse(() => throw Exception());
                  if (failure is DocumentNotFoundFailure) {
                    return null;
                  } else {
                    isThereAnyError = true;
                    setFailure(failure);
                    return null;
                  }
                } else {
                  final ProductEntity product = res.getOrElse(
                    () => throw Exception(),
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
                }
              } else {
                final cartOffer = cartItem as CartOfferEntity;
                if (isThereAnyError) return null;

                final CancelToken ct = CancelToken();
                getCartOfferCancelToken.add(ct);

                final offerRes = await getOfferUseCase.call(
                  accessToken: AppConstants.accessToken,
                  offerAddressHeadersEntity: cartOffer.offerAddressHeaders,
                  cancelToken: ct,
                );

                if (offerRes.isLeft()) {
                  final failure = offerRes.swap().getOrElse(
                    () => throw Exception(),
                  );
                  if (failure is DocumentNotFoundFailure) {
                    return null;
                  } else {
                    isThereAnyError = true;
                    setFailure(failure);
                    return null;
                  }
                } else {
                  final OfferEntity offer = offerRes.getOrElse(
                    () => throw Exception(),
                  );
                  List<CancelToken> temp = [];
                  final List<OfferProductWithRealProductsValues?> realProducts =
                      await Future.wait(
                        offer.offerProducts.map((op) async {
                          final ct = CancelToken();
                          temp.add(ct);
                          getCartOfferProductsCancelToken.addAll({
                            offer.offerId!: temp,
                          });

                          if (isThereAnyError) return null;

                          final productRes = await getProductUseCase.call(
                            accessToken: AppConstants.accessToken,
                            productAddressHeadersEntity:
                                op.productAddressHeadersEntity,
                            cancelToken: ct,
                          );

                          if (productRes.isLeft()) {
                            isThereAnyError = true;
                            final failure = productRes.swap().getOrElse(
                              () => throw Exception(),
                            );
                            if (failure is DocumentNotFoundFailure) {
                              return null;
                            } else {
                              setFailure(failure);
                              return null;
                            }
                          } else {
                            final ProductEntity product = productRes.getOrElse(
                              () => throw Exception(),
                            );

                            ProductEntity updatedProduct = product.copyWith(
                              productSpecifies: op.productSpecifies,
                              productAdditions: op.productAdditions,
                            );

                            return OfferProductWithRealProductsValues(
                              offerProduct: updatedProduct,
                              offerProductOfferPieces:
                                  op.offerProductOfferPieces,
                            );
                          }
                        }),
                      );
                  cancelGetCartOfferProductsToken();
                  final cleanedProducts = realProducts
                      .whereType<OfferProductWithRealProductsValues>()
                      .toList();

                  return CartOfferWithRealProductValues(
                    cartOfferEntity: CartOfferEntity(
                      offerAddressHeaders: cartItem.offerAddressHeaders,
                      offerProducts: cartItem.offerProducts,
                      itemQuantity: cartItem.itemQuantity,
                      itemNotes: cartItem.itemNotes,
                      cartItemId: cartItem.cartItemId,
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
                }
              }
            }),
          );
      cancelGetCartProductToken();
      cancelGetCartOfferToken();
      cartItems.addAll(
        realCartItems.whereType<CartItemWithRealValuesAbstractClass>().toList(),
      );
    }
  }

  Future<void> removeItemFromCart({required String itemId}) async {
    Map<String, bool> temp = Map<String, bool>.of(state.isDeletingItemsMap)
      ..update(itemId, (oldValue) {
        return true;
      });
    emit(state.copyWith(isDeletingItemsMap: temp));

    removeItemCancelToken?.cancel();
    removeItemCancelToken = CancelToken();

    final res = await removeItemFromCartUseCase.call(
      accessToken: AppConstants.accessToken!,
      userId: Constants.user!.id!,
      itemId: itemId,
      cancelToken: removeItemCancelToken!,
    );

    removeItemCancelToken?.cancel();

    if (res.isLeft()) {
      final failure = res.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      temp = Map<String, bool>.of(state.isDeletingItemsMap)
        ..update(itemId, (oldValue) {
          return false;
        });
      return emit(state.copyWith(isDeletingItemsMap: temp));
    } else {
      cartItems.removeWhere(
        (item) => item is CartProductWithRealValues
            ? item.cartProductEntity.cartItemId! == itemId
            : (item as CartOfferWithRealProductValues)
                      .cartOfferEntity
                      .cartItemId! ==
                  itemId,
      );
      temp = Map<String, bool>.of(state.isDeletingItemsMap)..remove(itemId);
      start();
    }
  }
}
