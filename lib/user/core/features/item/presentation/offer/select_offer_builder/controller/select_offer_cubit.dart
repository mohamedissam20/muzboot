import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart' show Failure;
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/cart_item.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/add_offer_to_cart_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_offer_existence_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import '../../../../domain/use_cases/check_cart_item_existence_use_case.dart';
import '../../../../domain/use_cases/increase_cart_offer_quantity_use_case.dart';
import '../../../../domain/entities/offer_entities/cart_offer_entity.dart';
import '../../../../domain/entities/review/reviews_entity.dart';
import 'package:collection/collection.dart';

class SelectOfferCubit extends Cubit<SelectOfferStates> {
  final AddOfferToCartUseCase addOfferToCartUseCase;
  final CheckCartItemExistenceUseCase checkCartItemExistenceUseCase;
  final CheckOfferExistenceUseCase checkOfferExistenceUseCase;
  final CheckProductExistenceUseCase checkProductExistenceUseCase;
  final IncreaseCartItemQuantityUseCase increaseCartItemQuantityUseCase;
  SelectOfferCubit({
    required this.addOfferToCartUseCase,
    required this.checkCartItemExistenceUseCase,
    required this.checkOfferExistenceUseCase,
    required this.checkProductExistenceUseCase,
    required this.increaseCartItemQuantityUseCase,
  }) : super(SelectOfferStates.initial());

  static SelectOfferCubit get(context) {
    return BlocProvider.of(context);
  }

  List<String> images = [];
  TextEditingController notesController = TextEditingController();

  CancelToken? addOfferToCartCancelToken;
  CancelToken? checkCartOfferExistenceCancelToken;
  CancelToken? checkOfferExistenceCancelToken;
  Map<String, List<CancelToken>> checkOfferProductsExistenceCancelToken = {};
  void cancelCheckOfferProductsExistenceToken() {
    for (final MapEntry<String, List<CancelToken>> entry
        in checkOfferProductsExistenceCancelToken.entries) {
      for (final CancelToken cancelToken in entry.value) {
        cancelToken.cancel();
      }
    }
  }

  CancelToken? increaseCartOfferQuantityCancelToken;

  @override
  void emit(SelectOfferStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    addOfferToCartCancelToken?.cancel();
    checkCartOfferExistenceCancelToken?.cancel();
    checkOfferExistenceCancelToken?.cancel();
    cancelCheckOfferProductsExistenceToken();
    increaseCartOfferQuantityCancelToken?.cancel();
    return super.close();
  }

  void start({required OfferWithRealProductsValues offer}) {
    images = [];

    List<String> checkedProductsTemp = [];

    for (int i = 0; i < offer.offerProducts.length; i++) {
      images.add(offer.offerProducts[i].offerProduct.productImages[0]);

      if (offer.offerProducts[i].offerProduct.productSpecifies.isEmpty ||
          (state.selectedSpecifies.isNotEmpty &&
              state.selectedSpecifies.keys.toList().contains(
                offer.offerProducts[i].offerProduct.productName,
              ) &&
              state
                      .selectedSpecifies[offer
                          .offerProducts[i]
                          .offerProduct
                          .productName]!
                      .length ==
                  offer.offerProducts[i].offerProduct.productSpecifies.length &&
              state
                  .selectedSpecifies[offer
                      .offerProducts[i]
                      .offerProduct
                      .productName]!
                  .values
                  .any(
                    (map) =>
                        map.length ==
                        offer.offerProducts[i].offerProductOfferPieces,
                  ) &&
              state
                  .selectedSpecifies[offer
                      .offerProducts[i]
                      .offerProduct
                      .productName]!
                  .values
                  .any(
                    (innerMap) =>
                        innerMap.length ==
                        offer.offerProducts[i].offerProductOfferPieces,
                  ))) {
        checkedProductsTemp.add(
          offer.offerProducts[i].offerProduct.productName,
        );
      }
    }

    Map<String, int> nameCounter = {};
    Map<String, int> firstIndex = {};

    for (int i = 0; i < offer.offerProducts.length; i++) {
      final product = offer.offerProducts[i].offerProduct;
      final name = product.productName;

      if (!nameCounter.containsKey(name)) {
        nameCounter[name] = 1;
        firstIndex[name] = i;
      } else {
        nameCounter[name] = nameCounter[name]! + 1;

        final firstI = firstIndex[name]!;
        final firstProduct = offer.offerProducts[firstI].offerProduct;

        if (!firstProduct.productName.endsWith(' 1')) {
          offer.offerProducts[firstI] = offer.offerProducts[firstI].copyWith(
            offerProduct: firstProduct.copyWith(productName: "$name 1"),
          );
        }

        offer.offerProducts[i] = offer.offerProducts[i].copyWith(
          offerProduct: product.copyWith(
            productName: "$name ${nameCounter[name]}",
          ),
        );
      }
    }

    emit(
      state.copyWith(
        oldPrice: getOldAndNewPrice(offer, state.counter).oldPrice,
        newPrice: getOldAndNewPrice(offer, state.counter).newPrice,
        checkedProducts: List<String>.from(checkedProductsTemp),
      ),
    );
  }

  double getOfferOldPrice({required OfferWithRealProductsValues offer}) {
    double theOldPrice = 0;
    for (OfferProductWithRealProductsValues offerProduct
        in offer.offerProducts) {
      theOldPrice +=
          (offerProduct.offerProduct.productPrice +
          offerProduct.offerProductOfferPieces);
    }
    return theOldPrice;
  }

  void handleOpedSpecificsAndAdditions(int productIndex) {
    if (state.openedSpecificsAndAdditions == null) {
      emit(state.copyWith(openedSpecificsAndAdditions: productIndex));
    } else {
      if (state.openedSpecificsAndAdditions == productIndex) {
        emit(state.copyWith(openedSpecificsAndAdditions: null));
      } else {
        emit(state.copyWith(openedSpecificsAndAdditions: productIndex));
      }
    }
  }

  OfferPrices getOldAndNewPrice(
    OfferWithRealProductsValues offer,
    int counter,
  ) {
    num allAdditionsTemp = 0;
    for (OfferProductWithRealProductsValues product in offer.offerProducts) {
      for (String addition
          in product.offerProduct.productAdditions.keys.toList()) {
        for (int i = 0; i < product.offerProductOfferPieces; i++) {
          if (state.selectedAdditions.isNotEmpty &&
              state.selectedAdditions.keys.toList().contains(
                product.offerProduct.productName,
              ) &&
              state
                  .selectedAdditions[product.offerProduct.productName]!
                  .isNotEmpty &&
              state.selectedAdditions[product.offerProduct.productName]!.keys
                  .toList()
                  .contains("$i") &&
              state
                  .selectedAdditions[product.offerProduct.productName]!["$i"]!
                  .isNotEmpty &&
              state
                  .selectedAdditions[product.offerProduct.productName]!["$i"]!
                  .keys
                  .toList()
                  .contains(addition) &&
              state.selectedAdditions[product
                      .offerProduct
                      .productName]!["$i"]![addition] !=
                  null) {
            allAdditionsTemp =
                allAdditionsTemp +
                state.selectedAdditions[product
                    .offerProduct
                    .productName]!["$i"]![addition]!;
          }
        }
      }
    }

    num theOldPrice = 0;
    for (OfferProductWithRealProductsValues offerProduct
        in offer.offerProducts) {
      theOldPrice +=
          (offerProduct.offerProduct.productPrice +
          offerProduct.offerProductOfferPieces);
    }

    return OfferPrices(
      oldPrice: (theOldPrice + allAdditionsTemp) * counter,
      newPrice: (offer.offerNewPrice + allAdditionsTemp) * counter,
    );
  }

  void changeCurrentTap({required CurrentTap currentTap}) =>
      emit(state.copyWith(currentTap: currentTap));

  void nextPiece({required String offerProductName}) => emit(
    state.copyWith(
      offerProductPiecesCounter:
          Map<String, int>.of(state.offerProductPiecesCounter)..update(
            offerProductName,
            (int oldValue) =>
                state.offerProductPiecesCounter[offerProductName]! + 1,
            ifAbsent: () => 1,
          ),
    ),
  );

  void previousPiece({required String offerProductName}) => emit(
    state.copyWith(
      offerProductPiecesCounter:
          Map<String, int>.of(state.offerProductPiecesCounter)..update(
            offerProductName,
            (int oldValue) =>
                state.offerProductPiecesCounter[offerProductName]! - 1,
          ),
    ),
  );

  Map<String, Map<String, Map<String, String>>> deepCopySpecifies(
    Map<String, Map<String, Map<String, String>>> original,
  ) {
    return original.map(
      (k, v) => MapEntry(
        k,
        v.map((k2, v2) => MapEntry(k2, Map<String, String>.from(v2))),
      ),
    );
  }

  void selectSpecificOption({
    required OfferProductWithRealProductsValues selectedOfferProduct,
    required int productNumberOfPieces,
    required int specifyIndex,
    required int optionIndex,
  }) {
    Map<String, Map<String, Map<String, String>>> temp = deepCopySpecifies(
      state.selectedSpecifies,
    );
    Map<String, Map<String, String>> selectedSpecificsTemp = {};
    Map<String, String> selectedSpecificsOptionsTemp = {};

    if (temp[selectedOfferProduct.offerProduct.productName] != null) {
      selectedSpecificsTemp =
          temp[selectedOfferProduct.offerProduct.productName]!;
    } else {
      selectedSpecificsTemp = {};
    }

    if (selectedSpecificsTemp[selectedOfferProduct
            .offerProduct
            .productSpecifies
            .keys
            .toList()[specifyIndex]] !=
        null) {
      selectedSpecificsOptionsTemp =
          selectedSpecificsTemp[selectedOfferProduct
              .offerProduct
              .productSpecifies
              .keys
              .toList()[specifyIndex]]!;
    } else {
      selectedSpecificsOptionsTemp = {};
    }

    selectedSpecificsOptionsTemp.addAll({
      "$productNumberOfPieces":
          selectedOfferProduct
              .offerProduct
              .productSpecifies[selectedOfferProduct
              .offerProduct
              .productSpecifies
              .keys
              .toList()[specifyIndex]][optionIndex],
    });
    selectedSpecificsTemp.addAll({
      selectedOfferProduct.offerProduct.productSpecifies.keys
              .toList()[specifyIndex]:
          selectedSpecificsOptionsTemp,
    });

    temp[selectedOfferProduct.offerProduct.productName] = selectedSpecificsTemp;

    List<String> checkedProductsTemp = List<String>.from(state.checkedProducts);
    if (temp.containsKey(selectedOfferProduct.offerProduct.productName) &&
        temp[selectedOfferProduct.offerProduct.productName]!.length ==
            selectedOfferProduct.offerProduct.productSpecifies.length &&
        temp[selectedOfferProduct.offerProduct.productName]!.values.every(
          (map) => map.length == selectedOfferProduct.offerProductOfferPieces,
        )) {
      checkedProductsTemp.add(selectedOfferProduct.offerProduct.productName);
    }

    emit(
      state.copyWith(
        selectedSpecifies: Map<String, Map<String, Map<String, String>>>.of(
          temp,
        ),
        checkedProducts: List<String>.from(checkedProductsTemp),
      ),
    );
  }

  Map<String, Map<String, Map<String, num>>> deepCopyAdditions(
    Map<String, Map<String, Map<String, num>>> original,
  ) {
    return original.map(
      (k, v) => MapEntry(
        k,
        v.map((k2, v2) => MapEntry(k2, Map<String, num>.from(v2))),
      ),
    );
  }

  void selectOrDeselectAddition({
    required OfferProductWithRealProductsValues selectedOfferProduct,
    required int productNumberOfPieces,
    required int additionIndex,
    required OfferWithRealProductsValues offer,
  }) {
    Map<String, Map<String, Map<String, num>>> temp = deepCopyAdditions(
      state.selectedAdditions,
    );

    final bool ifSelectedAdditionsNotEmpty = temp.isNotEmpty;
    if (ifSelectedAdditionsNotEmpty) {
      final bool ifThisOfferProductIsInSelectedAdditions = temp.keys
          .toList()
          .contains(selectedOfferProduct.offerProduct.productName);
      if (ifThisOfferProductIsInSelectedAdditions) {
        final bool ifThisSelectedOfferProductMapContainsThisOfferPieceIndex =
            temp[selectedOfferProduct.offerProduct.productName]!.keys
                .toList()
                .contains("$productNumberOfPieces");
        if (ifThisSelectedOfferProductMapContainsThisOfferPieceIndex) {
          final bool ifThisOptionIsSelected =
              temp[selectedOfferProduct
                      .offerProduct
                      .productName]!["$productNumberOfPieces"]!
                  .keys
                  .toList()
                  .contains(
                    selectedOfferProduct.offerProduct.productAdditions.keys
                        .toList()[additionIndex],
                  );
          if (ifThisOptionIsSelected) {
            deSelectAddition(
              selectedOfferProduct: selectedOfferProduct,
              productNumberOfPieces: productNumberOfPieces,
              additionIndex: additionIndex,
              temp: temp,
            );
          } else {
            selectAddition(
              selectedOfferProduct: selectedOfferProduct,
              productNumberOfPieces: productNumberOfPieces,
              additionIndex: additionIndex,
              temp: temp,
            );
          }
        } else {
          selectAddition(
            selectedOfferProduct: selectedOfferProduct,
            productNumberOfPieces: productNumberOfPieces,
            additionIndex: additionIndex,
            temp: temp,
          );
        }
      } else {
        selectAddition(
          selectedOfferProduct: selectedOfferProduct,
          productNumberOfPieces: productNumberOfPieces,
          additionIndex: additionIndex,
          temp: temp,
        );
      }
    } else {
      selectAddition(
        selectedOfferProduct: selectedOfferProduct,
        productNumberOfPieces: productNumberOfPieces,
        additionIndex: additionIndex,
        temp: temp,
      );
    }

    emit(
      state.copyWith(
        selectedAdditions: Map<String, Map<String, Map<String, num>>>.of(temp),
      ),
    );

    emit(
      state.copyWith(
        oldPrice: getOldAndNewPrice(offer, state.counter).oldPrice,
        newPrice: getOldAndNewPrice(offer, state.counter).newPrice,
      ),
    );
  }

  void deSelectAddition({
    required OfferProductWithRealProductsValues selectedOfferProduct,
    required int productNumberOfPieces,
    required int additionIndex,
    required Map<String, Map<String, Map<String, num>>> temp,
  }) {
    temp[selectedOfferProduct
            .offerProduct
            .productName]!["$productNumberOfPieces"]!
        .remove(
          selectedOfferProduct.offerProduct.productAdditions.keys
              .toList()[additionIndex],
        );

    if (temp[selectedOfferProduct
            .offerProduct
            .productName]!["$productNumberOfPieces"]!
        .isEmpty) {
      temp[selectedOfferProduct.offerProduct.productName]!.remove(
        "$productNumberOfPieces",
      );
    }
    if (temp[selectedOfferProduct.offerProduct.productName]!.isEmpty) {
      temp.remove(selectedOfferProduct.offerProduct.productName);
    }
  }

  void selectAddition({
    required OfferProductWithRealProductsValues selectedOfferProduct,
    required int productNumberOfPieces,
    required int additionIndex,
    required Map<String, Map<String, Map<String, num>>> temp,
  }) {
    Map<String, Map<String, num>> selectedAdditionsTemp = {};
    Map<String, num> selectedAdditionsOptionsTemp = {};

    if (temp.keys.toList().contains(
      selectedOfferProduct.offerProduct.productName,
    )) {
      selectedAdditionsTemp =
          temp[selectedOfferProduct.offerProduct.productName]!;
    } else {
      selectedAdditionsTemp = {};
    }

    if (selectedAdditionsTemp.keys.toList().contains(
      "$productNumberOfPieces",
    )) {
      selectedAdditionsOptionsTemp =
          selectedAdditionsTemp["$productNumberOfPieces"]!;
    } else {
      selectedAdditionsOptionsTemp = {};
    }

    selectedAdditionsOptionsTemp.addAll({
      selectedOfferProduct.offerProduct.productAdditions.keys
              .toList()[additionIndex]:
          selectedOfferProduct
              .offerProduct
              .productAdditions[selectedOfferProduct
              .offerProduct
              .productAdditions
              .keys
              .toList()[additionIndex]],
    });

    selectedAdditionsTemp.addAll({
      "$productNumberOfPieces": selectedAdditionsOptionsTemp,
    });

    temp[selectedOfferProduct.offerProduct.productName] = selectedAdditionsTemp;
  }

  void increaseCounter(OfferWithRealProductsValues offer) => emit(
    state.copyWith(
      counter: state.counter + 1,
      oldPrice: getOldAndNewPrice(offer, state.counter + 1).oldPrice,
      newPrice: getOldAndNewPrice(offer, state.counter + 1).newPrice,
    ),
  );

  void decreaseCounter(OfferWithRealProductsValues offer) => emit(
    state.copyWith(
      counter: state.counter - 1,
      oldPrice: getOldAndNewPrice(offer, state.counter - 1).oldPrice,
      newPrice: getOldAndNewPrice(offer, state.counter - 1).newPrice,
    ),
  );

  void closeReviews() {
    emit(state.copyWith(isReviewsOpened: false));
  }

  void openReviews() {
    emit(state.copyWith(isReviewsOpened: true));
  }

  void getReviews(OfferWithRealProductsValues offer) async {
    emit(state.copyWith(isReviewsOpened: true, isReviewsLoading: true));

    await Future.delayed(const Duration(seconds: 3));

    emit(
      state.copyWith(
        isReviewsLoading: false,
        reviews: List<ReviewsEntity>.from([]),
      ),
    );
  }

  Future<void> addButton(OfferWithRealProductsValues offer) async {
    for (OfferProductWithRealProductsValues product in offer.offerProducts) {
      if (!state.checkedProducts.contains(product.offerProduct.productName)) {
        showToast(
          text: "please, check ${product.offerProduct.productName}",
          state: ToastStates.error,
        );
        return;
      }
    }

    emit(state.copyWith(startLoading: true));

    checkOfferExistenceCancelToken?.cancel();
    checkOfferExistenceCancelToken = CancelToken();

    final Either<Failure, bool> checkOfferExistence =
        await checkOfferExistenceUseCase.call(
          offerAddressHeaders: OfferAddressHeadersEntity(
            offerPartition: offer.offerPartition.partitionId,
            offerBrand: offer.offerBrand.brandId!,
            offerId: offer.offerId,
          ),
          cancelToken: checkOfferExistenceCancelToken!,
        );

    if (checkOfferExistence.isLeft()) {
      final failure = checkOfferExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    } else {
      final bool checkOfferExistenceResult = checkOfferExistence.getOrElse(
        () => throw Exception(),
      );
      if (!checkOfferExistenceResult) {
        showToast(text: "Sorry: offer not found", state: ToastStates.error);
        return emit(state.copyWith(startLoading: false));
      }
    }

    List<CancelToken> temp = [];
    Failure? serverFailure;
    List<String> productExistenceFailure = [];
    await Future.wait(
      offer.offerProducts.map((op) async {
        final ct = CancelToken();
        temp.add(ct);
        checkOfferProductsExistenceCancelToken.addAll({offer.offerId: temp});

        if (serverFailure != null) return;
        if (productExistenceFailure.isNotEmpty) return;

        final productRes = await checkProductExistenceUseCase.call(
          productAddressHeaders: ProductAddressHeadersEntity(
            productPartition: op.offerProduct.productPartition.partitionId,
            productBrand: op.offerProduct.productBrand.brandId!,
            productCategory: op.offerProduct.productCategory.categoryId,
            productId: op.offerProduct.productId!,
          ),
          cancelToken: ct,
        );

        if (productRes.isLeft()) {
          final failure = productRes.swap().getOrElse(() => throw Exception());

          if (failure is NotFoundFailure) {
            return;
          } else {
            serverFailure = failure;
            return;
          }
        } else {
          final bool productExisted = productRes.getOrElse(
            () => throw Exception(),
          );
          if (productExisted) {
            return;
          } else {
            productExistenceFailure.add(op.offerProduct.productName);
            return;
          }
        }
      }),
    );
    cancelCheckOfferProductsExistenceToken();
    if (serverFailure != null) {
      showToast(text: serverFailure!.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    }
    if (productExistenceFailure.isNotEmpty) {
      showToast(
        text:
            "Sorry: $productExistenceFailure not found, We will notify the owner",
        state: ToastStates.error,
      );
      return emit(state.copyWith(startLoading: false));
    }

    checkCartOfferExistenceCancelToken?.cancel();
    checkCartOfferExistenceCancelToken = CancelToken();

    final Either<Failure, CartItem?> checkCartOfferExistence =
        await checkCartItemExistenceUseCase.call(
          userId: AppConstants.user!.id!,
          itemId: offer.offerId,
          isOffer: true,
          cancelToken: checkCartOfferExistenceCancelToken!,
        );

    checkCartOfferExistenceCancelToken?.cancel();

    if (checkCartOfferExistence.isLeft()) {
      final failure = checkCartOfferExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    } else {
      final CartOfferEntity? cartOffer =
          checkCartOfferExistence.getOrElse(() => null) as CartOfferEntity?;

      if (cartOffer != null) {
        final bool theSameOffer = isSameOffer(
          offer: offer,
          cartOffer: cartOffer,
        );

        if (theSameOffer) {
          final int totalQuantity = cartOffer.itemQuantity + state.counter;
          if (offer.offerMaxPieces != null &&
              totalQuantity > offer.offerMaxPieces!) {
            showToast(
              text: "Sorry, You have exceeded the limit",
              state: ToastStates.error,
            );
            return emit(state.copyWith(startLoading: false));
          } else {
            increaseCartOfferQuantityCancelToken?.cancel();
            increaseCartOfferQuantityCancelToken = CancelToken();

            final Either<Failure, Unit> increaseCartOfferQuantityResult =
                await increaseCartItemQuantityUseCase.call(
                  cartId: cartOffer.cartItemId!,
                  totalQuantity: totalQuantity,
                  userId: AppConstants.user!.id!,
                  cancelToken: increaseCartOfferQuantityCancelToken!,
                );

            increaseCartOfferQuantityCancelToken?.cancel();

            if (increaseCartOfferQuantityResult.isLeft()) {
              final failure = increaseCartOfferQuantityResult.swap().getOrElse(
                () => throw Exception(),
              );
              showToast(text: failure.message, state: ToastStates.error);
              return emit(state.copyWith(startLoading: false));
            } else {
              emit(
                FinishSubmittingOffer(
                  previousState: state,
                  anyCartChanges: true,
                ),
              );
            }
          }
        } else {
          finishAddOfferToCart(offer: offer);
        }
      } else {
        finishAddOfferToCart(offer: offer);
      }
    }
  }

  bool isSameOffer({
    required OfferWithRealProductsValues offer,
    required CartOfferEntity cartOffer,
  }) {
    if (cartOffer.itemNotes !=
        (notesController.text.trim().isNotEmpty
            ? notesController.text.trim()
            : null)) {
      return false;
    }

    for (final OfferProductEntity cartProduct in cartOffer.offerProducts) {
      final OfferProductWithRealProductsValues? matchingOfferProduct = offer
          .offerProducts
          .firstWhereOrNull(
            (p) =>
                p.offerProduct.productId ==
                cartProduct.productAddressHeadersEntity.productId,
          );

      if (matchingOfferProduct == null) {
        return false;
      }

      final deepEq = const DeepCollectionEquality.unordered();

      if (!deepEq.equals(
        (state.selectedSpecifies[matchingOfferProduct
                    .offerProduct
                    .productName] !=
                null
            ? Map<String, dynamic>.of(
                state.selectedSpecifies[matchingOfferProduct
                    .offerProduct
                    .productName]!,
              )
            : {}),
        cartProduct.productSpecifies,
      )) {
        return false;
      }

      if (!deepEq.equals(
        (state.selectedAdditions[matchingOfferProduct
                    .offerProduct
                    .productName] !=
                null
            ? Map<String, dynamic>.of(
                state.selectedAdditions[matchingOfferProduct
                    .offerProduct
                    .productName]!,
              )
            : {}),
        cartProduct.productAdditions,
      )) {
        return false;
      }
    }

    return true;
  }

  Future<Either<Failure, Unit>> addOfferToCart({
    required OfferWithRealProductsValues offer,
  }) async {
    return await addOfferToCartUseCase.call(
      userId: AppConstants.user!.id!,
      cartOfferEntity: CartOfferEntity(
        offerAddressHeaders: OfferAddressHeadersEntity(
          offerPartition: offer.offerPartition.partitionId,
          offerBrand: offer.offerBrand.brandId!,
          offerId: offer.offerId,
        ),
        offerProducts: offer.offerProducts
            .map(
              (offerProduct) => OfferProductEntity(
                productAddressHeadersEntity: ProductAddressHeadersEntity(
                  productPartition:
                      offerProduct.offerProduct.productPartition.partitionId,
                  productBrand: offerProduct.offerProduct.productBrand.brandId!,
                  productCategory:
                      offerProduct.offerProduct.productCategory.categoryId,
                  productId: offerProduct.offerProduct.productId!,
                ),
                offerProductOfferPieces: offerProduct.offerProductOfferPieces,
                productSpecifies:
                    state.selectedSpecifies[offerProduct
                            .offerProduct
                            .productName] !=
                        null
                    ? Map<String, dynamic>.of(
                        state.selectedSpecifies[offerProduct
                            .offerProduct
                            .productName]!,
                      )
                    : {},
                productAdditions:
                    state.selectedAdditions[offerProduct
                            .offerProduct
                            .productName] !=
                        null
                    ? Map<String, dynamic>.of(
                        state.selectedAdditions[offerProduct
                            .offerProduct
                            .productName]!,
                      )
                    : {},
              ),
            )
            .toList(),
        itemQuantity: state.counter,
        itemNotes: notesController.text.trim().isNotEmpty
            ? notesController.text.trim()
            : null,
        cartItemId: null,
      ),
      cancelToken: addOfferToCartCancelToken!,
    );
  }

  Future<void> finishAddOfferToCart({
    required OfferWithRealProductsValues offer,
  }) async {
    addOfferToCartCancelToken?.cancel();
    addOfferToCartCancelToken = CancelToken();

    final Either<Failure, Unit> addOfferToCartResult = await addOfferToCart(
      offer: offer,
    );

    addOfferToCartCancelToken?.cancel();

    addOfferToCartResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        return emit(state.copyWith(startLoading: false));
      },
      (_) {
        emit(FinishSubmittingOffer(previousState: state, anyCartChanges: true));
      },
    );
  }
}

class OfferPrices extends Equatable {
  final num oldPrice;
  final num newPrice;

  const OfferPrices({required this.oldPrice, required this.newPrice});

  @override
  List<Object?> get props => [oldPrice, newPrice];
}
