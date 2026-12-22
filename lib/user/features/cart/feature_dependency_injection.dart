import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/cart/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/cart/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/cart/data/repository_implementation/cart_repository_implementation.dart';
import 'package:shopping/user/features/cart/domain/repository_abstraction/cart_repository_abstraction.dart';
import 'package:shopping/user/features/cart/domain/use_cases/add_product_to_cart_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_cart_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/check_product_existence_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/get_cart_products_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/increase_cart_product_quantity_use_case.dart';
import 'package:shopping/user/features/cart/domain/use_cases/remove_item_from_cart_use_case.dart';
import 'package:shopping/user/features/cart/presentation/controller/cart_cubit.dart';

void registerCartFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<RemoteDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () => RemoteDataSourceImplementation(
        dioHelper: serviceLocator<DioHelper>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<CartRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<CartRepositoryAbstraction>(
      () => CartRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
        sharedRepositoryImplementationMethods:
            serviceLocator<SharedRepositoryImplementationMethods>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<AddProductToCartUseCase>()) {
    serviceLocator.registerLazySingleton<AddProductToCartUseCase>(
      () => AddProductToCartUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<CheckCartProductExistenceUseCase>()) {
    serviceLocator.registerLazySingleton<CheckCartProductExistenceUseCase>(
      () => CheckCartProductExistenceUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<CheckProductExistenceUseCase>()) {
    serviceLocator.registerLazySingleton<CheckProductExistenceUseCase>(
      () => CheckProductExistenceUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<IncreaseCartProductQuantityUseCase>()) {
    serviceLocator.registerLazySingleton<IncreaseCartProductQuantityUseCase>(
      () => IncreaseCartProductQuantityUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetCartProductsUseCase>()) {
    serviceLocator.registerLazySingleton<GetCartProductsUseCase>(
      () => GetCartProductsUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RemoveItemFromCartUseCase>()) {
    serviceLocator.registerLazySingleton<RemoveItemFromCartUseCase>(
      () => RemoveItemFromCartUseCase(
        repositoryAbstraction: serviceLocator<CartRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<CartCubit>()) {
    serviceLocator.registerFactory<CartCubit>(
      () => CartCubit(
        getCartProductsUseCase: serviceLocator<GetCartProductsUseCase>(),
        removeItemFromCartUseCase: serviceLocator<RemoveItemFromCartUseCase>(),
      ),
    );
  }
}
