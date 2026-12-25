import 'package:get_it/get_it.dart';
import 'package:shopping/user/modules/application/features/home_layout/controller/home_layout_cubit.dart';

void registerHomeLayoutFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<HomeLayoutCubit>()) {
    serviceLocator.registerFactory<HomeLayoutCubit>(HomeLayoutCubit.new);
  }
}
