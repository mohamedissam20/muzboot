import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/remember_me/presentation/controller/remember_me_cubit.dart';

void registerRememberMeFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LoadRememberedAccountUseCase>(
    () => LoadRememberedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
      getUserDataRepositoryAbstraction:
          serviceLocator<GetUserDataRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<ActivateSavedAccountUseCase>(
    () => ActivateSavedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<PrepareForAnotherAccountUseCase>(
    () => PrepareForAnotherAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RemoveSavedAccountUseCase>(
    () => RemoveSavedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<ClearInvalidSessionUseCase>(
    () => ClearInvalidSessionUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<RememberMeCubit>(
    () => RememberMeCubit(
      loadRememberedAccountUseCase:
          serviceLocator<LoadRememberedAccountUseCase>(),
      activateSavedAccountUseCase:
          serviceLocator<ActivateSavedAccountUseCase>(),
      prepareForAnotherAccountUseCase:
          serviceLocator<PrepareForAnotherAccountUseCase>(),
      removeSavedAccountUseCase: serviceLocator<RemoveSavedAccountUseCase>(),
      clearInvalidSessionUseCase: serviceLocator<ClearInvalidSessionUseCase>(),
    ),
  );
}
