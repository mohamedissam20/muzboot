import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/item/presentation/product_details/controller/select_product_cubit.dart';
import 'package:shopping/user/features/cart/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';

void registerItemFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<SelectProductCubit>()) {
    serviceLocator.registerFactory<SelectProductCubit>(
      () => SelectProductCubit(
        addProductToCartUseCase: serviceLocator<AddProductToCartUseCase>(),
        checkProductExistenceUseCase:
            serviceLocator<CheckProductExistenceUseCase>(),
        increaseCartProductQuantityUseCase:
            serviceLocator<IncreaseCartProductQuantityUseCase>(),
        checkCartProductExistenceUseCase:
            serviceLocator<CheckCartProductExistenceUseCase>(),
      ),
    );
  }
}
