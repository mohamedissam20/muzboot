import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/controller/remember_me_cubit.dart';

void registerRememberMePresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<RememberMeCubit>()) {
    serviceLocator.registerFactoryParam<RememberMeCubit, SessionEntity?, void>(
      (SessionEntity? initialSession, void _) => RememberMeCubit(
        refreshRememberedSessionUseCase:
            serviceLocator<RefreshRememberedSessionUseCase>(),
        activateSavedAccountUseCase:
            serviceLocator<ActivateSavedAccountUseCase>(),
        removeSavedAccountUseCase: serviceLocator<RemoveSavedAccountUseCase>(),
        initialSession: initialSession,
      ),
    );
  }
}
