import 'dart:async';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../../../../components/toast.dart';
import '../../../../domain/use_cases/add_product_to_cart_use_case.dart';
import '../../../../domain/use_cases/check_product_existence_use_case.dart';
import '../../../../domain/entities/product_entities/cart_product_entity.dart';
import '../../../../domain/entities/review/reviews_entity.dart';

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

  void start(num productPrice) {
    emit(state.copyWith(productPrice: productPrice));
  }

  void selectSpecifyOption({
    required String specify,
    required int optionIndex,
  }) {
    Map<String, int> temp = Map<String, int>.of(state.selectedSpecifies);
    temp[specify] = optionIndex; //updating
    emit(state.copyWith(selectedSpecifies: temp));
  }

  void selectAndUnselectAddition(String addition, num additionCost) {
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

  void decreaseCounter(ProductEntity product) {
    num totalSelectedAdditionsPrice = state.selectedAdditions.fold(
      0,
      (theSum, addition) =>
          theSum + product.productAdditions[addition],
    );

    emit(
      state.copyWith(
        counter: state.counter - 1,
        productPrice:
            state.productPrice -
            (product.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void increaseCounter(ProductEntity product) {
    num totalSelectedAdditionsPrice = state.selectedAdditions.fold(
      0,
      (theSum, addition) =>
          theSum + product.productAdditions[addition],
    );

    emit(
      state.copyWith(
        counter: state.counter + 1,
        productPrice:
            state.productPrice +
            (product.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void closeReviews() {
    emit(state.copyWith(isReviewsOpened: false));
  }

  void openReviews() {
    emit(state.copyWith(isReviewsOpened: true));
  }

  void getReviews(ProductEntity product) async {
    emit(state.copyWith(isReviewsOpened: true, isReviewsLoading: true));

    await Future.delayed(const Duration(seconds: 3));

    emit(
      state.copyWith(
        isReviewsLoading: false,
        reviews: List<ReviewsEntity>.from([]),
      ),
    );
  }

  void addButton(ProductEntity product) async {
    Map<String, dynamic> finalSpecifies = {};
    for (String selectedSpecify in state.selectedSpecifies.keys.toList()) {
      finalSpecifies.addAll({
        selectedSpecify:
            product.productSpecifies[selectedSpecify][state
                .selectedSpecifies[selectedSpecify]],
      });
    }

    Map<String, dynamic> finalAdditions = {};
    for (String selectedAddition in state.selectedAdditions) {
      finalAdditions.addAll({
        selectedAddition:
            product.productAdditions[selectedAddition],
      });
    }

    emit(state.copyWith(startLoading: true));

    checkProductExistenceCancelToken?.cancel();
    checkProductExistenceCancelToken = CancelToken();

    final Either<Failure, bool> checkProductExistence =
        await checkProductExistenceUseCase.call(
          productAddressHeaders: ProductAddressHeadersEntity(
            productPartition: product.productPartition.partitionId,
            productBrand: product.productBrand.brandId!,
            productCategory: product.productCategory.categoryId,
            productId: product.productId!,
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
          userId: AppConstants.user!.id!,
          productId: product.productId!,
          cancelToken: checkCartProductExistenceCancelToken!,
        );

    if (checkCartProductExistence.isLeft()) {
      final failure = checkCartProductExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(startLoading: false));
    } else {
      final CartProductEntity? cartProduct = checkCartProductExistence.getOrElse(() => null);

      if (cartProduct != null) {
        final bool theSameProduct = isSameProduct(
          product: product,
          cartProduct: cartProduct,
          productSpecifies: finalSpecifies,
          productAdditions: finalAdditions,
        );

        if (theSameProduct) {
          final int totalQuantity = cartProduct.productQuantity + state.counter;
          if (product.productMaxPieces != null &&
              totalQuantity > product.productMaxPieces!) {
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
                  cartId: cartProduct.cartProductId!,
                  totalQuantity: totalQuantity,
                  userId: AppConstants.user!.id!,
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
    required ProductEntity product,
    required CartProductEntity cartProduct,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) {
    if (cartProduct.productNotes !=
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
    required ProductEntity product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) async {
    return await addProductToCartUseCase.call(
      userId: AppConstants.user!.id!,
      cartProductEntity: CartProductEntity(
        productAddressHeaders: ProductAddressHeadersEntity(
          productPartition: product.productPartition.partitionId,
          productBrand: product.productBrand.brandId!,
          productCategory: product.productCategory.categoryId,
          productId: product.productId!,
        ),
        productSpecifies: productSpecifies,
        productAdditions: productAdditions,
        productQuantity: state.counter,
        productNotes: notesController.text.trim().isNotEmpty
            ? notesController.text.trim()
            : null,
        cartProductId: null,
      ),
      cancelToken: addProductToCartCancelToken!,
    );
  }

  Future<void> finishAddProductToCart({
    required ProductEntity product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) async {
    addProductToCartCancelToken?.cancel();
    addProductToCartCancelToken = CancelToken();

    final Either<Failure, Unit> addProductToCartResult =
        await addProductToCart(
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
