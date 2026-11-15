import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/domain.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'handlers/remind_me_handler.dart';
import 'remind_me_states.dart';

class RemindMeCubit extends Cubit<RemindMeStates> {
  final LoadRememberedAccountUseCase loadRememberedAccountUseCase;
  final ActivateSavedAccountUseCase activateSavedAccountUseCase;
  final PrepareForAnotherAccountUseCase prepareForAnotherAccountUseCase;
  final RemoveSavedAccountUseCase removeSavedAccountUseCase;
  final ClearInvalidSessionUseCase clearInvalidSessionUseCase;

  late final RemindMeHandler remindMeHandler;

  RemindMeCubit({
    required this.loadRememberedAccountUseCase,
    required this.activateSavedAccountUseCase,
    required this.prepareForAnotherAccountUseCase,
    required this.removeSavedAccountUseCase,
    required this.clearInvalidSessionUseCase,
  }) : super(RemindMeStates.initial()) {
    remindMeHandler = RemindMeHandler(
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
    remindMeHandler.dispose();
    await super.close();
  }

  @override
  void emit(RemindMeStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  String? name;
  String? image;
  GlobalKey<FormState> key = GlobalKey<FormState>();

  UserDataEntity? navigationUserDataEntity;

  Future<void> getUserData({required UserDataEntity? userData}) =>
      remindMeHandler.getUserData(userData: userData);

  Future<RemoveSavedAccountResultEntity> removeSavedAccount() =>
      remindMeHandler.removeSavedAccount();

  Future<Either<Failure, Unit>> activateSavedAccount() =>
      remindMeHandler.activateSavedAccount();

  Future<Either<Failure, Unit>> prepareForAnotherAccount() =>
      remindMeHandler.prepareForAnotherAccount();
}
