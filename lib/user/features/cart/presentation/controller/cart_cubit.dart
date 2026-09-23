import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_products_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';

import '../../../../core/components/toast.dart';
import '../../domain/entities/cart_item_with_real_values.dart';

class CartCubit extends Cubit<CartStates> {
  final GetCartProductsUseCase getCartProductsUseCase;
  final RemoveItemFromCartUseCase removeItemFromCartUseCase;

  CartCubit({
    required this.getCartProductsUseCase,
    required this.removeItemFromCartUseCase,
  }) : super(CartStates.initial());

  CancelToken? getCartProductsCancelToken;
  CancelToken? removeItemCancelToken;

  @override
  void emit(CartStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getCartProductsCancelToken?.cancel();
    removeItemCancelToken?.cancel();
    return super.close();
  }

  List cartProducts = [];

  Future<void> start() async {
    emit(state.copyWith(startLoading: Loading()));

    getCartProductsCancelToken?.cancel();
    getCartProductsCancelToken = CancelToken();

    final gettingCartItems = await getCartProductsUseCase.call(
      userId: AppConstants.user!.id!,
      cancelToken: getCartProductsCancelToken!,
    );

    getCartProductsCancelToken!.cancel();

    if (gettingCartItems.isLeft()) {
      final failure = gettingCartItems.swap().getOrElse(
        () => throw Exception(),
      );
      return emit(
        state.copyWith(startLoading: FailureLoading(failure.message)),
      );
    }

    cartProducts = gettingCartItems.getOrElse(() => throw Exception());

    final Map<String, bool> isDeletingItemsMap = {
      for (final item in cartProducts.whereType<CartProductWithRealValues>())
        item.cartProductEntity.cartProductId!: false,
    };

    emit(
      state.copyWith(
        startLoading: SuccessfulLoading(),
        isDeletingItemsMap: isDeletingItemsMap,
      ),
    );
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
      userId: AppConstants.user!.id!,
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
      cartProducts.removeWhere(
            (item) => (item as CartProductWithRealValues).cartProductEntity.cartProductId! == itemId,
      );
      temp = Map<String, bool>.of(state.isDeletingItemsMap)..remove(itemId);
      emit(
        state.copyWith(
          isDeletingItemsMap: temp,
        ),
      );
    }
  }
}
