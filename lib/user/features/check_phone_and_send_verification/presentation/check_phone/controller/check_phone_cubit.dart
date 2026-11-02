import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/verification_code_challenge.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';

import 'check_phone_states.dart';
import 'handlers/check_phone_handler.dart';

class CheckPhoneCubit extends Cubit<CheckPhoneStates> {
  final SendPhoneVerificationUseCase sendWhatsappVerificationUseCase;

  late final CheckPhoneHandler checkPhoneHandler;

  CheckPhoneCubit({required this.sendWhatsappVerificationUseCase})
    : super(CheckPhoneStates.initial()) {
    checkPhoneHandler = CheckPhoneHandler(
      this,
      sendWhatsappVerificationUseCase: sendWhatsappVerificationUseCase,
    );
  }

  String? myCode;
  bool clearText = false;
  Timer? timer;
  final VerificationCodeChallenge verificationCodeChallenge =
      VerificationCodeChallenge();
  CancelToken? cancelToken;

  @override
  void emit(CheckPhoneStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  void emitCheckPhoneState(CheckPhoneStates nextState) {
    emit(nextState);
  }

  void emitFailToSendPhone() {
    emit(FailToSendPhone(previousState: state));
  }

  void emitSuccessState() {
    emit(SuccessfulState(previousState: state));
  }

  void startTimer() => checkPhoneHandler.startTimer();

  @override
  Future<void> close() async {
    checkPhoneHandler.dispose();
    await super.close();
  }

  Future<void> sendMessage({required String phone}) =>
      checkPhoneHandler.sendMessage(phone: phone);

  void submitCode(String code) => checkPhoneHandler.submitCode(code);

  void enableOrDisableContinueButton(bool activeContinueButton) =>
      checkPhoneHandler.enableOrDisableContinueButton(activeContinueButton);
}
