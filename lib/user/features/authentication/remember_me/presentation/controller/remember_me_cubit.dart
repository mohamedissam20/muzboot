import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/clear_invalid_session_use_case.dart';
import 'package:shopping/user/features/authentication/session_management/domain/use_cases/remove_saved_account_use_case.dart';
import 'handlers/remember_me_handler.dart';
import 'remember_me_states.dart';

class RememberMeCubit extends Cubit<RememberMeStates> {
  final LoadRememberedAccountUseCase loadRememberedAccountUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;
  final ClearInvalidSessionUseCase clearInvalidSessionUseCase;

  late final RememberMeHandler rememberMeHandler;

  RememberMeCubit({
    required this.loadRememberedAccountUseCase,
    required this.activateSavedAccountUseCase,
    required this.removeSavedAccountUseCase,
    required this.clearInvalidSessionUseCase,
  }) : super(RememberMeStates.initial()) {
    rememberMeHandler = RememberMeHandler(
      this,
      loadRememberedAccountUseCase: loadRememberedAccountUseCase,
      activateSavedAccountUseCase: activateSavedAccountUseCase,
      removeSavedAccountUseCase: removeSavedAccountUseCase,
      clearInvalidSessionUseCase: clearInvalidSessionUseCase,
    );
  }

  @override
  Future<void> close() async {
    rememberMeHandler.dispose();
    await super.close();
  }

  @override
  void emit(RememberMeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> getUserData({required UserDataEntity? userData}) =>
      rememberMeHandler.getUserData(userData: userData);

  Future<RemoveSavedAccountResultEntity> removeSavedAccount() =>
      rememberMeHandler.removeSavedAccount();

  Future<Either<Failure, Unit>> activateSavedAccount() =>
      rememberMeHandler.activateSavedAccount();

  void prepareForAnotherAccount() {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
  }
}
