import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/repository_implementation/refresh_tokens_repository_implementation.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/repository_abstraction/refresh_tokens_repository_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

void registerRefreshTokensFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  RefreshTokensRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<RefreshTokensRepositoryAbstraction>(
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

    serviceLocator.registerLazySingleton<RefreshTokensRepositoryAbstraction>(
      () => RefreshTokensRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<RefreshCurrentSessionUseCase>(
    () => RefreshCurrentSessionUseCase(
      refreshTokensRepositoryAbstraction:
          serviceLocator<RefreshTokensRepositoryAbstraction>(),
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RefreshRememberedSessionUseCase>(
    () => RefreshRememberedSessionUseCase(
      refreshTokensRepositoryAbstraction:
          serviceLocator<RefreshTokensRepositoryAbstraction>(),
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );
}
