import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/review/reviews_entity.dart';
import 'package:shopping/user/features/cart/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../select_product_cubit.dart';
import '../select_product_states.dart';

class SelectProductHandler {
  final SelectProductCubit _cubit;
  final AddProductToCartUseCase addProductToCartUseCase;
  final CheckCartProductExistenceUseCase checkCartProductExistenceUseCase;
  final CheckProductExistenceUseCase checkProductExistenceUseCase;
  final IncreaseCartProductQuantityUseCase increaseCartProductQuantityUseCase;

  SelectProductHandler(
    this._cubit, {
    required this.addProductToCartUseCase,
    required this.checkCartProductExistenceUseCase,
    required this.checkProductExistenceUseCase,
    required this.increaseCartProductQuantityUseCase,
  });

  CancelToken? addProductToCartCancelToken;
  CancelToken? checkCartProductExistenceCancelToken;
  CancelToken? checkProductExistenceCancelToken;
  CancelToken? increaseCartProductQuantityCancelToken;

  void start(num productPrice) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(productPrice: productPrice));
  }

  void selectSpecifyOption({
    required String specify,
    required int optionIndex,
  }) {
    if (_cubit.isClosed) return;
    final temp = Map<String, int>.of(_cubit.state.selectedSpecifies);
    temp[specify] = optionIndex;
    _cubit.emit(_cubit.state.copyWith(selectedSpecifies: temp));
  }

  void selectAndUnselectAddition(String addition, num additionCost) {
    if (_cubit.isClosed) return;
    if (_cubit.state.selectedAdditions.contains(addition)) {
      _cubit.emit(
        _cubit.state.copyWith(
          selectedAdditions: List<String>.from(_cubit.state.selectedAdditions)
            ..remove(addition),
          productPrice:
              _cubit.state.productPrice - (additionCost * _cubit.state.counter),
        ),
      );
    } else {
      _cubit.emit(
        _cubit.state.copyWith(
          selectedAdditions: List<String>.from(_cubit.state.selectedAdditions)
            ..add(addition),
          productPrice:
              _cubit.state.productPrice + (additionCost * _cubit.state.counter),
        ),
      );
    }
  }

  void decreaseCounter(ProductEntity product) {
    if (_cubit.isClosed) return;
    num totalSelectedAdditionsPrice = _cubit.state.selectedAdditions.fold(
      0,
      (num theSum, addition) => theSum + product.productAdditions[addition],
    );

    _cubit.emit(
      _cubit.state.copyWith(
        counter: _cubit.state.counter - 1,
        productPrice:
            _cubit.state.productPrice -
            (product.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void increaseCounter(ProductEntity product) {
    if (_cubit.isClosed) return;
    num totalSelectedAdditionsPrice = _cubit.state.selectedAdditions.fold(
      0,
      (num theSum, addition) => theSum + product.productAdditions[addition],
    );

    _cubit.emit(
      _cubit.state.copyWith(
        counter: _cubit.state.counter + 1,
        productPrice:
            _cubit.state.productPrice +
            (product.productPrice + totalSelectedAdditionsPrice),
      ),
    );
  }

  void closeReviews() {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(isReviewsOpened: false));
  }

  void openReviews() {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(isReviewsOpened: true));
  }

  Future<void> getReviews(ProductEntity product) async {
    if (_cubit.isClosed) return;
    _cubit.emit(
      _cubit.state.copyWith(isReviewsOpened: true, isReviewsLoading: true),
    );

    await Future.delayed(const Duration(seconds: 3));
    if (_cubit.isClosed) return;

    _cubit.emit(
      _cubit.state.copyWith(
        isReviewsLoading: false,
        reviews: List<ReviewsEntity>.from([]),
      ),
    );
  }

  Future<void> addButton(ProductEntity product) async {
    if (_cubit.isClosed) return;

    final Map<String, dynamic> finalSpecifies = {};
    for (String selectedSpecify
        in _cubit.state.selectedSpecifies.keys.toList()) {
      finalSpecifies.addAll({
        selectedSpecify:
            product.productSpecifies[selectedSpecify][_cubit
                .state
                .selectedSpecifies[selectedSpecify]],
      });
    }

    final Map<String, dynamic> finalAdditions = {};
    for (String selectedAddition in _cubit.state.selectedAdditions) {
      finalAdditions.addAll({
        selectedAddition: product.productAdditions[selectedAddition],
      });
    }

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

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

    if (_cubit.isClosed) return;

    if (checkProductExistence.isLeft()) {
      final failure = checkProductExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(_cubit.state.copyWith(startLoading: false));
      return;
    }

    final bool checkProductExistenceResult = checkProductExistence.getOrElse(
      () => throw Exception(),
    );
    if (!checkProductExistenceResult) {
      showToast(text: 'Sorry: product not found', state: ToastStates.error);
      _cubit.emit(_cubit.state.copyWith(startLoading: false));
      return;
    }

    checkCartProductExistenceCancelToken?.cancel();
    checkCartProductExistenceCancelToken = CancelToken();

    final Either<Failure, CartProductEntity?> checkCartProductExistence =
        await checkCartProductExistenceUseCase.call(
          userId: AppConstants.user!.id!,
          productId: product.productId!,
          cancelToken: checkCartProductExistenceCancelToken!,
        );

    if (_cubit.isClosed) return;

    if (checkCartProductExistence.isLeft()) {
      final failure = checkCartProductExistence.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      _cubit.emit(_cubit.state.copyWith(startLoading: false));
      return;
    }

    final CartProductEntity? cartProduct = checkCartProductExistence.getOrElse(
      () => null,
    );

    if (cartProduct != null) {
      final bool theSameProduct = isSameProduct(
        product: product,
        cartProduct: cartProduct,
        productSpecifies: finalSpecifies,
        productAdditions: finalAdditions,
      );

      if (theSameProduct) {
        final int totalQuantity =
            cartProduct.productQuantity + _cubit.state.counter;
        if (product.productMaxPieces != null &&
            totalQuantity > product.productMaxPieces!) {
          showToast(
            text: 'Sorry, You have exceeded the limit',
            state: ToastStates.error,
          );
          _cubit.emit(_cubit.state.copyWith(startLoading: false));
          return;
        }

        increaseCartProductQuantityCancelToken?.cancel();
        increaseCartProductQuantityCancelToken = CancelToken();

        final Either<Failure, Unit> increaseCartProductQuantityResult =
            await increaseCartProductQuantityUseCase.call(
              cartId: cartProduct.cartProductId!,
              totalQuantity: totalQuantity,
              userId: AppConstants.user!.id!,
              cancelToken: increaseCartProductQuantityCancelToken!,
            );

        if (_cubit.isClosed) return;

        if (increaseCartProductQuantityResult.isLeft()) {
          final failure = increaseCartProductQuantityResult.swap().getOrElse(
            () => throw Exception(),
          );
          showToast(text: failure.message, state: ToastStates.error);
          _cubit.emit(_cubit.state.copyWith(startLoading: false));
          return;
        }

        _cubit.emit(
          FinishSubmittingProduct(
            previousState: _cubit.state,
            anyCartChanges: true,
          ),
        );
        return;
      }
    }

    await finishAddProductToCart(
      product: product,
      productSpecifies: finalSpecifies,
      productAdditions: finalAdditions,
    );
  }

  bool isSameProduct({
    required ProductEntity product,
    required CartProductEntity cartProduct,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) {
    if (cartProduct.productNotes !=
        (_cubit.notesController.text.trim().isNotEmpty
            ? _cubit.notesController.text.trim()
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
    return addProductToCartUseCase.call(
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
        productQuantity: _cubit.state.counter,
        productNotes: _cubit.notesController.text.trim().isNotEmpty
            ? _cubit.notesController.text.trim()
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
    if (_cubit.isClosed) return;

    addProductToCartCancelToken?.cancel();
    addProductToCartCancelToken = CancelToken();

    final Either<Failure, Unit> addProductToCartResult = await addProductToCart(
      product: product,
      productSpecifies: productSpecifies,
      productAdditions: productAdditions,
    );

    if (_cubit.isClosed) return;

    addProductToCartResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emit(_cubit.state.copyWith(startLoading: false));
      },
      (_) {
        _cubit.emit(
          FinishSubmittingProduct(
            previousState: _cubit.state,
            anyCartChanges: true,
          ),
        );
      },
    );
  }

  void dispose() {
    addProductToCartCancelToken?.cancel();
    checkCartProductExistenceCancelToken?.cancel();
    checkProductExistenceCancelToken?.cancel();
    increaseCartProductQuantityCancelToken?.cancel();
  }
}
