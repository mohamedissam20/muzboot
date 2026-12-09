import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/data/data_source/local/authentication_local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/data/data_source/remote/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/data/data_source/remote/authentication_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/data/repository_implementation/authentication_repository_implementation.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/get_access_token_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/forget_password/feature_dependency_injection.dart';

void registerAuthenticationFeatureDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator
      .isRegistered<AuthenticationLocalDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AuthenticationLocalDataSourceAbstraction>(
          () => AuthenticationLocalDataSourceImplementation(
            cacheHelper: serviceLocator<CacheHelper>(),
            secureStorageHelper: serviceLocator<SecureStorageHelper>(),
          ),
        );
  }

  if (!serviceLocator
      .isRegistered<AuthenticationRemoteDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AuthenticationRemoteDataSourceAbstraction>(
          () => AuthenticationRemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<AuthenticationRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<AuthenticationRepositoryAbstraction>(
      () => AuthenticationRepositoryImplementation(
        localDataSourceAbstraction:
            serviceLocator<AuthenticationLocalDataSourceAbstraction>(),
        remoteDataSourceAbstraction:
            serviceLocator<AuthenticationRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetAccessTokenUseCase>()) {
    serviceLocator.registerLazySingleton<GetAccessTokenUseCase>(
      () => GetAccessTokenUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RefreshCurrentSessionUseCase>()) {
    serviceLocator.registerLazySingleton<RefreshCurrentSessionUseCase>(
      () => RefreshCurrentSessionUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SendPasswordRecoveryEmailUseCase>()) {
    serviceLocator.registerLazySingleton<SendPasswordRecoveryEmailUseCase>(
      () => SendPasswordRecoveryEmailUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  registerForgetPasswordPresentationDependencies(
    serviceLocator: serviceLocator,
  );
}
