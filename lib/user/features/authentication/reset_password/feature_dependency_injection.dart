import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import 'data/data.dart';
import 'domain/domain.dart';
import 'presentation/controller/reset_password_cubit.dart';

void registerResetPasswordFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  ResetPasswordRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<ResetPasswordRepositoryAbstraction>(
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

    serviceLocator.registerLazySingleton<ResetPasswordRepositoryAbstraction>(
      () => ResetPasswordRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<SendResetPasswordEmailUseCase>(
    () => SendResetPasswordEmailUseCase(
      resetPasswordRepositoryAbstraction:
          serviceLocator<ResetPasswordRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<ResetPasswordCubit>(
    () => ResetPasswordCubit(
      sendResetPasswordEmailUseCase:
          serviceLocator<SendResetPasswordEmailUseCase>(),
    ),
  );
}
