import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/constants.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';

import '../../../../core/components/toast.dart';
import '../../domain/entities/cart_item_with_real_values.dart';

class CartCubit extends Cubit<CartStates> {
  final GetCartItemsUseCase getCartItemsUseCase;
  final RemoveItemFromCartUseCase removeItemFromCartUseCase;

  CartCubit({
    required this.getCartItemsUseCase,
    required this.removeItemFromCartUseCase,
  }) : super(CartStates.initial());

  CancelToken? getCartItemsCancelToken;
  CancelToken? removeItemCancelToken;

  @override
  void emit(CartStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    getCartItemsCancelToken?.cancel();
    removeItemCancelToken?.cancel();
    return super.close();
  }

  List<CartItemWithRealValuesAbstractClass> cartItems = [];

  Future<void> start() async {
    emit(state.copyWith(startLoading: Loading()));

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
      return emit(
        state.copyWith(startLoading: FailureLoading(failure.message)),
      );
    }

    cartItems = gettingCartItems.getOrElse(() => throw Exception());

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
