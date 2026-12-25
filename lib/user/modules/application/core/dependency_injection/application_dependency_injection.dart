import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/logout/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_implementation.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_implementation.dart';
import 'package:shopping/user/modules/application/data/repository_implementation/application_repository_implementation.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';

void registerApplicationDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<ApplicationLocalDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<ApplicationLocalDataSourceAbstraction>(
      ApplicationLocalDataSourceImplementation.new,
    );
  }

  if (!serviceLocator.isRegistered<ApplicationRemoteDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<ApplicationRemoteDataSourceAbstraction>(
          ApplicationRemoteDataSourceImplementation.new,
        );
  }

  if (!serviceLocator.isRegistered<ApplicationRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<ApplicationRepositoryAbstraction>(
      () => ApplicationRepositoryImplementation(
        applicationLocalDataSourceAbstraction:
            serviceLocator<ApplicationLocalDataSourceAbstraction>(),
        applicationRemoteDataSourceAbstraction:
            serviceLocator<ApplicationRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ApplicationCubit>()) {
    serviceLocator.registerFactory<ApplicationCubit>(
      () => ApplicationCubit(logoutUseCase: serviceLocator<LogoutUseCase>()),
    );
  }
}
