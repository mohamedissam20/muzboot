import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/remember_me/controller/remember_me_cubit.dart';

void registerRememberMePresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<RememberMeCubit>()) {
    serviceLocator.registerFactory<RememberMeCubit>(
      () => RememberMeCubit(
        refreshRememberedSessionUseCase:
            serviceLocator<RefreshRememberedSessionUseCase>(),
        activateSavedAccountUseCase:
            serviceLocator<ActivateSavedAccountUseCase>(),
        removeSavedAccountUseCase: serviceLocator<RemoveSavedAccountUseCase>(),
      ),
    );
  }
}
