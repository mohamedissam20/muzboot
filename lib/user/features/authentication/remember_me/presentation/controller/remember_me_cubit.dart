import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/domain.dart';
import 'handlers/remember_me_handler.dart';
import 'remember_me_states.dart';

class RememberMeCubit extends Cubit<RememberMeStates> {
  final LoadRememberedAccountUseCase loadRememberedAccountUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final PrepareForAnotherAccountUseCase prepareForAnotherAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;
  final ClearInvalidSessionUseCase clearInvalidSessionUseCase;

  late final RememberMeHandler rememberMeHandler;

  RememberMeCubit({
    required this.loadRememberedAccountUseCase,
    required this.activateSavedAccountUseCase,
    required this.prepareForAnotherAccountUseCase,
    required this.removeSavedAccountUseCase,
    required this.clearInvalidSessionUseCase,
  }) : super(RememberMeStates.initial()) {
    rememberMeHandler = RememberMeHandler(
      this,
      loadRememberedAccountUseCase: loadRememberedAccountUseCase,
      activateSavedAccountUseCase: activateSavedAccountUseCase,
      prepareForAnotherAccountUseCase: prepareForAnotherAccountUseCase,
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

  Future<Either<Failure, Unit>> prepareForAnotherAccount() =>
      rememberMeHandler.prepareForAnotherAccount();
}
