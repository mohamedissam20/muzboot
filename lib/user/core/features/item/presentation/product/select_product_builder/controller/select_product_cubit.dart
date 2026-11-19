import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/core/features/item/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/core/features/item/presentation/product/select_product_builder/controller/select_product_states.dart';

import '../../../../domain/use_cases/add_product_to_cart_use_case.dart';
import '../../../../domain/use_cases/check_product_existence_use_case.dart';
import '../../../../domain/entities/product_entities/cart_product_entity.dart';
import 'handlers/select_product_handler.dart';

class SelectProductCubit extends Cubit<SelectProductStates> {
  final AddProductToCartUseCase addProductToCartUseCase;
  final CheckCartProductExistenceUseCase checkCartProductExistenceUseCase;
  final CheckProductExistenceUseCase checkProductExistenceUseCase;
  final IncreaseCartProductQuantityUseCase increaseCartProductQuantityUseCase;

  late final SelectProductHandler selectProductHandler;

  SelectProductCubit({
    required this.addProductToCartUseCase,
    required this.checkCartProductExistenceUseCase,
    required this.checkProductExistenceUseCase,
    required this.increaseCartProductQuantityUseCase,
  }) : super(SelectProductStates.initial()) {
    selectProductHandler = SelectProductHandler(
      this,
      addProductToCartUseCase: addProductToCartUseCase,
      checkCartProductExistenceUseCase: checkCartProductExistenceUseCase,
      checkProductExistenceUseCase: checkProductExistenceUseCase,
      increaseCartProductQuantityUseCase: increaseCartProductQuantityUseCase,
    );
  }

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
  Future<void> close() async {
    selectProductHandler.dispose();
    notesController.dispose();
    await super.close();
  }

  void start(num productPrice) => selectProductHandler.start(productPrice);

  void selectSpecifyOption({
    required String specify,
    required int optionIndex,
  }) => selectProductHandler.selectSpecifyOption(
        specify: specify,
        optionIndex: optionIndex,
      );

  void selectAndUnselectAddition(String addition, num additionCost) =>
      selectProductHandler.selectAndUnselectAddition(addition, additionCost);

  void decreaseCounter(ProductEntity product) =>
      selectProductHandler.decreaseCounter(product);

  void increaseCounter(ProductEntity product) =>
      selectProductHandler.increaseCounter(product);

  void closeReviews() => selectProductHandler.closeReviews();

  void openReviews() => selectProductHandler.openReviews();

  void getReviews(ProductEntity product) => selectProductHandler.getReviews(product);

  void addButton(ProductEntity product) => selectProductHandler.addButton(product);

  bool isSameProduct({
    required ProductEntity product,
    required CartProductEntity cartProduct,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) =>
      selectProductHandler.isSameProduct(
        product: product,
        cartProduct: cartProduct,
        productSpecifies: productSpecifies,
        productAdditions: productAdditions,
      );

  Future<Either<Failure, Unit>> addProductToCart({
    required ProductEntity product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) =>
      selectProductHandler.addProductToCart(
        product: product,
        productSpecifies: productSpecifies,
        productAdditions: productAdditions,
      );

  Future<void> finishAddProductToCart({
    required ProductEntity product,
    required Map<String, dynamic> productSpecifies,
    required Map<String, dynamic> productAdditions,
  }) =>
      selectProductHandler.finishAddProductToCart(
        product: product,
        productSpecifies: productSpecifies,
        productAdditions: productAdditions,
      );
}
