import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/remember_me/presentation/controller/remember_me_cubit.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/clear_invalid_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/remove_saved_account_use_case.dart';

void registerRememberMeFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LoadRememberedAccountUseCase>(
    () => LoadRememberedAccountUseCase(
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
      getUserDataRepositoryAbstraction:
          serviceLocator<GetUserDataRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<RememberMeCubit>(
    () => RememberMeCubit(
      loadRememberedAccountUseCase:
          serviceLocator<LoadRememberedAccountUseCase>(),
      activateSavedAccountUseCase:
          serviceLocator<ActivateSavedAccountUseCase>(),
      removeSavedAccountUseCase: serviceLocator<RemoveSavedAccountUseCase>(),
      clearInvalidSessionUseCase: serviceLocator<ClearInvalidSessionUseCase>(),
    ),
  );
}
