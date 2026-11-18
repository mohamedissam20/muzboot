import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import 'data/data.dart';
import 'domain/domain.dart';
import 'presentation/controller/payment_pin_cubit.dart';

void registerPaymentPinFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  PaymentPinRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<PaymentPinRepositoryAbstraction>(
      repositoryAbstraction,
    );
  } else {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () =>
          remoteDataSource ??
          RemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
    );

    serviceLocator.registerLazySingleton<PaymentPinRepositoryAbstraction>(
      () => PaymentPinRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<SetPinUseCase>(
    () => SetPinUseCase(
      paymentPinRepositoryAbstraction:
          serviceLocator<PaymentPinRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<PaymentPinCubit>(
    () => PaymentPinCubit(setPinUseCase: serviceLocator<SetPinUseCase>()),
  );
}
