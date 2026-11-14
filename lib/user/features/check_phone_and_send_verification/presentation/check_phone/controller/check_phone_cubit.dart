import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/verification_code_challenge.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';

import 'check_phone_states.dart';
import 'handlers/code_submit_handler.dart';
import 'handlers/send_phone_handler.dart';
import 'handlers/verification_timer_handler.dart';

class CheckPhoneCubit extends Cubit<CheckPhoneStates> {
  late final SendPhoneHandler sendPhoneHandler;
  late final VerificationTimerHandler verificationTimerHandler;
  late final CodeSubmitHandler codeSubmitHandler;

  CheckPhoneCubit({
    required SendPhoneVerificationUseCase sendWhatsappVerificationUseCase,
    VerificationCodeChallenge? verificationCodeChallenge,
  }) : verificationCodeChallenge =
           verificationCodeChallenge ?? VerificationCodeChallenge(),
       super(CheckPhoneStates.initial()) {
    verificationTimerHandler = VerificationTimerHandler(this);
    sendPhoneHandler = SendPhoneHandler(
      this,
      sendWhatsappVerificationUseCase: sendWhatsappVerificationUseCase,
    );
    codeSubmitHandler = CodeSubmitHandler(this);
  }

  String? myCode;
  bool clearText = false;
  final VerificationCodeChallenge verificationCodeChallenge;

  @override
  void emit(CheckPhoneStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    verificationTimerHandler.dispose();
    sendPhoneHandler.dispose();
    await super.close();
  }

  Future<void> sendMessage({required String phone}) =>
      sendPhoneHandler.sendMessage(phone: phone);

  void submitCode(String code) => codeSubmitHandler.submitCode(code);

  void handleCodeChanged() {
    if (clearText) clearText = false;
    myCode = null;
    enableOrDisableContinueButton(false);
  }

  void handleCodeComplete(String code) {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      myCode = null;
      enableOrDisableContinueButton(false);
      return;
    }
    myCode = code;
    enableOrDisableContinueButton(true);
  }

  void enableOrDisableContinueButton(bool activeContinueButton) =>
      codeSubmitHandler.enableOrDisableContinueButton(activeContinueButton);
}
