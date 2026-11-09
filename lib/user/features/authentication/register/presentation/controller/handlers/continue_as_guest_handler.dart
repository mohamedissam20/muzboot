import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class ContinueAsGuestHandler {
  final RegisterCubit _cubit;
  final AppCubit appCubit;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  ContinueAsGuestHandler(
    this._cubit, {
    required this.appCubit,
    required this.persistRememberMePreferenceUseCase,
  });

  Future<void> continueAsGuest() async {
    if (_cubit.isClosed || _cubit.state.startLoading) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    final persistenceResult = await persistRememberMePreferenceUseCase.call(
      rememberMe: false,
      refreshToken: '',
    );

    if (_cubit.isClosed) return;

    appCubit.clearAppData();

    if (!persistenceResult.sessionFlagStored) {
      showToast(
        text: persistenceResult.failures.isEmpty
            ? 'Saved sign-in could not be disabled. Please try again.'
            : persistenceResult.failures.first.message,
        state: ToastStates.error,
      );
      _cubit.emit(_cubit.state.copyWith(startLoading: false));
      return;
    }

    if (persistenceResult.failures.isNotEmpty) {
      showToast(
        text:
            'Guest mode is ready, but saved sign-in could not be fully cleared.',
        state: ToastStates.warning,
      );
    }

    _cubit.emit(NavigateToGuestHomeScreen(previousState: _cubit.state));
  }
}
