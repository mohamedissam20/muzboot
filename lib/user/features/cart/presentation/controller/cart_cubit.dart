import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_products_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_states.dart';

import 'handlers/cart_handler.dart';

class CartCubit extends Cubit<CartStates> {
  final GetCartProductsUseCase getCartProductsUseCase;
  final RemoveItemFromCartUseCase removeItemFromCartUseCase;

  late final CartHandler cartHandler;

  CartCubit({
    required this.getCartProductsUseCase,
    required this.removeItemFromCartUseCase,
  }) : super(CartStates.initial()) {
    cartHandler = CartHandler(
      this,
      getCartProductsUseCase: getCartProductsUseCase,
      removeItemFromCartUseCase: removeItemFromCartUseCase,
    );
  }

  CancelToken? getCartProductsCancelToken;
  CancelToken? removeItemCancelToken;

  @override
  void emit(CartStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    cartHandler.dispose();
    await super.close();
  }

  List cartProducts = [];

  Future<void> start() => cartHandler.start();

  Future<void> removeItemFromCart({required String itemId}) =>
      cartHandler.removeItemFromCart(itemId: itemId);
}
