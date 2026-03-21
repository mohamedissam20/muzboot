import 'dart:async';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/user/core/app_cubit/presentation/select_item/presentation/product/controller/select_product_states.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

import '../../../../../../../../shared/app_constants.dart';
import '../../../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../../../../shared/components/toast.dart';
import '../../../../../../constants.dart';
import '../../../../../../features/add_to_cart/domain/use_cases/add_product_to_cart_use_case.dart';
import '../../../../../../features/add_to_cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import '../../../../../../features/add_to_cart/domain/use_cases/check_product_existence_use_case.dart';
import '../../../../../../features/add_to_cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import '../../../../../../shared_entities_and_models/user/cart/product/cart_product_entity.dart';
import '../../../entities/reviews_entity.dart';

class SelectProductCubit extends Cubit<SelectProductStates> {
  final AddProductToCartUseCase addProductToCartUseCase;
  final CheckCartProductExistenceUseCase checkCartProductExistenceUseCase;
  final CheckProductExistenceUseCase checkProductExistenceUseCase;
  final IncreaseCartProductQuantityUseCase increaseCartProductQuantityUseCase;
  SelectProductCubit({
    required this.addProductToCartUseCase,
    required this.checkCartProductExistenceUseCase,
    required this.checkProductExistenceUseCase,
    required this.increaseCartProductQuantityUseCase,
  }) : super(SelectProductStates.initial());

  static SelectProductCubit get(context) {
    return BlocProvider.of(context);
  }

  PageController pageController = PageController();
  TextEditingController notesController = TextEditingController();

  CancelToken? addProductToCartCancelToken;
  CancelToken? checkCartProductExistenceCancelToken;
  CancelToken? checkProductExistenceCancelToken;
  CancelToken? increaseCartProductQuantityCancelToken;

  @override
  void emit(SelectProductStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    addProductToCartCancelToken?.cancel();
    checkCartProductExistenceCancelToken?.cancel();
    checkProductExistenceCancelToken?.cancel();
    increaseCartProductQuantityCancelToken?.cancel();
    return super.close();
  }

  void start(double productPrice) {
    emit(state.copyWith(productPrice: productPrice));
  }

  void selectImage(int selectedImageIndex) {
    emit(state.copyWith(selectedImage: selectedImageIndex));
  }

  void selectSpecifyOption({
    required String specify,
    required int optionIndex,
  }) {
    Map<String, int> temp = Map<String, int>.of(state.selectedSpecifies);
    temp[specify] = optionIndex; //updating
    emit(state.copyWith(selectedSpecifies: temp));
  }

  void selectAndUnselectAddition(String addition, double additionCost) {
    if (state.selectedAdditions.contains(addition)) {
      emit(
        state.copyWith(
          selectedAdditions: List<String>.from(state.selectedAdditions)
            ..remove(addition),
          productPrice: state.productPrice - (additionCost * state.counter),
        ),
      );
    } else {
      emit(
        state.copyWith(
          selectedAdditions: List<String>.from(state.selectedAdditions)
            ..add(addition),
          productPrice: state.productPrice + (additionCost * state.counter),
        ),
      );
    }
  }

  void decreaseCounter(ProductWithRealValues product) {
    double totalSelectedAdditionsPrice = state.selectedAdditions.fold(
      0,
      (theSum, addition) =>
          theSum + product.productEntity.productAdditions[addition],
    );

    emit(
      state.copyWith(
        counter: state.counter - 1,
        productPrice:
            state.productPrice -
            (product.productEntity.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void increaseCounter(ProductWithRealValues product) {
    double totalSelectedAdditionsPrice = state.selectedAdditions.fold(
      0,
      (theSum, addition) =>
          theSum + product.productEntity.productAdditions[addition],
    );

    emit(
      state.copyWith(
        counter: state.counter + 1,
        productPrice:
            state.productPrice +
            (product.productEntity.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void closeReviews() {
    emit(state.copyWith(isReviewsOpened: false));
  }

  void openReviews() {
    emit(state.copyWith(isReviewsOpened: true));
  }

  void getReviews(ProductWithRealValues product) async {
    emit(state.copyWith(isReviewsOpened: true, isReviewsLoading: true));

    await Future.delayed(const Duration(seconds: 3));

    emit(
      state.copyWith(
        isReviewsLoading: false,
        reviews: List<ReviewsEntity>.from([]),
      ),
    );
  }

  void addButton(ProductWithRealValues product) async {
    Map<String, dynamic> finalSpecifies = {};
    for (String selectedSpecify in state.selectedSpecifies.keys.toList()) {
      finalSpecifies.addAll({
        selectedSpecify:
            product.productEntity.productSpecifies[selectedSpecify][state
                .selectedSpecifies[selectedSpecify]],
      });
    }

    Map<String, dynamic> finalAdditions = {};
    for (String selectedAddition in state.selectedAdditions) {
      finalAdditions.addAll({
        selectedAddition:
            product.productEntity.productAdditions[selectedAddition],
      });
    }

    emit(state.copyWith(startLoading: true));

    checkProductExistenceCancelToken?.cancel();
    checkProductExistenceCancelToken = CancelToken();

    final Either<Failure, bool> checkProductExistence =
        await checkProductExistenceUseCase.call(
          accessToken: AppConstants.accessToken!,
          productAddressHeaders: ProductAddressHeadersEntity(
            productPartition: product.productEntity.productPartition,
            productBrand: product.productEntity.productBrand,
            productCategory: product.productEntity.productCategory,
            productId: product.productEntity.productId!,
          ),
          cancelToken: checkProductExistenceCancelToken!,
        );

    if (checkProductExistence.isLeft()) {
      final failure = checkProductExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    } else {
      final bool checkProductExistenceResult = checkProductExistence.getOrElse(
        () => throw Exception(),
      );
      if (!checkProductExistenceResult) {
        showToast(text: "Sorry: product not found", state: ToastStates.error);
        return emit(state.copyWith(startLoading: false));
      }
    }

    checkCartProductExistenceCancelToken?.cancel();
    checkCartProductExistenceCancelToken = CancelToken();

    final Either<Failure, CartProductEntity?> checkCartProductExistence =
        await checkCartProductExistenceUseCase.call(
          accessToken: AppConstants.accessToken!,
          userId: Constants.user!.id!,
          productId: product.productEntity.productId!,
          cancelToken: checkCartProductExistenceCancelToken!,
        );

    if (checkCartProductExistence.isLeft()) {
      final failure = checkCartProductExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    } else {
      final CartProductEntity? cartProduct = checkCartProductExistence
          .getOrElse(() => null);

      if (cartProduct != null) {
        final bool theSameProduct = isSameProduct(
          product: product,
          cartProduct: cartProduct,
          productSpecifies: finalSpecifies,
          productAdditions: finalAdditions,
        );

        if (theSameProduct) {
          final int totalQuantity = cartProduct.itemQuantity + state.counter;
          if (product.productEntity.productMaxPieces != null &&
              totalQuantity > product.productEntity.productMaxPieces!) {
            showToast(
              text: "Sorry, You have exceeded the limit",
              state: ToastStates.error,
            );
            return emit(state.copyWith(startLoading: false));
          } else {
            increaseCartProductQuantityCancelToken?.cancel();
            increaseCartProductQuantityCancelToken = CancelToken();

            final Either<Failure, Unit> increaseCartProductQuantityResult =
                await increaseCartProductQuantityUseCase.call(
                  accessToken: AppConstants.accessToken!,
                  cartId: cartProduct.cartItemId!,
                  totalQuantity: totalQuantity,
                  userId: Constants.user!.id!,
                  cancelToken: increaseCartProductQuantityCancelToken!,
                );

            if (increaseCartProductQuantityResult.isLeft()) {
              final failure = increaseCartProductQuantityResult
                  .swap()
                  .getOrElse(() => throw Exception());
              showToast(text: failure.message, state: ToastStates.error);
              return emit(state.copyWith(startLoading: false));
            } else {
              emit(
                FinishSubmittingProduct(
                  previousState: state,
                  anyCartChanges: true,
                ),
              );
            }
          }
        } else {
          finishAddProductToCart(
            product: product,
            productSpecifies: finalSpecifies,
            productAdditions: finalAdditions,
          );
        }
      } else {
        finishAddProductToCart(
          product: product,
          productSpecifies: finalSpecifies,
          productAdditions: finalAdditions,
        );
      }
    }
  }

  bool isSameProduct({
    required ProductWithRealValues product,
    required CartProductEntity cartProduct,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) {
    if (cartProduct.itemNotes !=
        (notesController.text.trim().isNotEmpty
            ? notesController.text.trim()
            : null)) {
      return false;
    }

    final deepEq = const DeepCollectionEquality.unordered();

    if (!deepEq.equals(productSpecifies, cartProduct.productSpecifies)) {
      return false;
    }

    if (!deepEq.equals(productAdditions, cartProduct.productAdditions)) {
      return false;
    }

    return true;
  }

  Future<Either<Failure, Unit>> addProductToCart({
    required ProductWithRealValues product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) async {
    return await addProductToCartUseCase.call(
      accessToken: AppConstants.accessToken!,
      userId: Constants.user!.id!,
      cartProductEntity: CartProductEntity(
        productAddressHeaders: ProductAddressHeadersEntity(
          productPartition: product.productEntity.productPartition,
          productBrand: product.productEntity.productBrand,
          productCategory: product.productEntity.productCategory,
          productId: product.productEntity.productId!,
        ),
        productSpecifies: productSpecifies,
        productAdditions: productAdditions,
        itemQuantity: state.counter,
        itemNotes: notesController.text.trim().isNotEmpty
            ? notesController.text.trim()
            : null,
        cartItemId: null,
      ),
      cancelToken: addProductToCartCancelToken!,
    );
  }

  Future<void> finishAddProductToCart({
    required ProductWithRealValues product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) async {
    addProductToCartCancelToken?.cancel();
    addProductToCartCancelToken = CancelToken();

    final Either<Failure, Unit> addProductToCartResult = await addProductToCart(
      product: product,
      productSpecifies: productSpecifies,
      productAdditions: productAdditions,
    );

    return addProductToCartResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        return emit(state.copyWith(startLoading: false));
      },
      (_) {
        emit(
          FinishSubmittingProduct(previousState: state, anyCartChanges: true),
        );
      },
    );
  }
}
