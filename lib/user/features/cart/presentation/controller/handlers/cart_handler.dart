import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/cart/domain/entities/cart_item_with_real_values.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_products_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';

import '../cart_cubit.dart';

class CartHandler {
  final CartCubit _cubit;
  final GetCartProductsUseCase getCartProductsUseCase;
  final RemoveItemFromCartUseCase removeItemFromCartUseCase;

  CartHandler(
    this._cubit, {
    required this.getCartProductsUseCase,
    required this.removeItemFromCartUseCase,
  });

  CancelToken? getCartProductsCancelToken;
  CancelToken? removeItemCancelToken;

  Future<void> start() async {
    if (_cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: Loading()));

    getCartProductsCancelToken?.cancel();
    getCartProductsCancelToken = CancelToken();

    final result = await getCartProductsUseCase.call(
      userId: AppConstants.user!.id!,
      cancelToken: getCartProductsCancelToken!,
    );

    if (_cubit.isClosed) return;

    getCartProductsCancelToken!.cancel();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      _cubit.emit(
        _cubit.state.copyWith(startLoading: FailureLoading(failure.message)),
      );
      return;
    }

    _cubit.cartProducts = result.getOrElse(() => throw Exception());

    final Map<String, bool> isDeletingItemsMap = {
      for (final item in _cubit.cartProducts.whereType<CartProductWithRealValues>())
        item.cartProductEntity.cartProductId!: false,
    };

    _cubit.emit(
      _cubit.state.copyWith(
        startLoading: SuccessfulLoading(),
        isDeletingItemsMap: isDeletingItemsMap,
      ),
    );
  }

  Future<void> removeItemFromCart({required String itemId}) async {
    if (_cubit.isClosed) return;

    final Map<String, bool> temp = Map<String, bool>.of(_cubit.state.isDeletingItemsMap)
      ..update(itemId, (oldValue) => true);
    _cubit.emit(_cubit.state.copyWith(isDeletingItemsMap: temp));

    removeItemCancelToken?.cancel();
    removeItemCancelToken = CancelToken();

    final result = await removeItemFromCartUseCase.call(
      userId: AppConstants.user!.id!,
      itemId: itemId,
      cancelToken: removeItemCancelToken!,
    );

    if (_cubit.isClosed) return;

    removeItemCancelToken?.cancel();

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      final updated = Map<String, bool>.of(_cubit.state.isDeletingItemsMap)
        ..update(itemId, (oldValue) => false);
      _cubit.emit(_cubit.state.copyWith(isDeletingItemsMap: updated));
      return;
    }

    _cubit.cartProducts.removeWhere(
      (item) =>
          (item as CartProductWithRealValues)
              .cartProductEntity
              .cartProductId! ==
          itemId,
    );
    final cleaned = Map<String, bool>.of(_cubit.state.isDeletingItemsMap)..remove(itemId);
    _cubit.emit(_cubit.state.copyWith(isDeletingItemsMap: cleaned));
  }

  void dispose() {
    getCartProductsCancelToken?.cancel();
    removeItemCancelToken?.cancel();
  }
}
