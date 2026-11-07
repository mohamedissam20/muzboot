import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/verification_code_challenge.dart';
import '../../../domain/use_cases/send_email_verification_use_case.dart';
import 'check_email_states.dart';
import 'handlers/code_submit_handler.dart';
import 'handlers/send_email_handler.dart';
import 'handlers/verification_timer_handler.dart';

class CheckMailCubit extends Cubit<CheckMailStates> {
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;

  // UI state variables (accessed by handlers)
  String? myCode;
  bool clearText = false;
  final VerificationCodeChallenge verificationCodeChallenge =
      VerificationCodeChallenge();

  late final VerificationTimerHandler verificationTimerHandler;
  late final SendEmailHandler sendEmailHandler;
  late final CodeSubmitHandler codeSubmitHandler;

  CheckMailCubit({required this.sendEmailVerificationUseCase})
    : super(CheckMailStates.initial()) {
    verificationTimerHandler = VerificationTimerHandler(this);
    sendEmailHandler = SendEmailHandler(
      this,
      sendEmailVerificationUseCase: sendEmailVerificationUseCase,
    );
    codeSubmitHandler = CodeSubmitHandler(this);
  }

  @override
  void emit(CheckMailStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    verificationTimerHandler.dispose();
    sendEmailHandler.dispose();
    await super.close();
  }

  // --- Forwarding Methods to Handlers ---

  void startTimer() => verificationTimerHandler.startTimer();

  Future<void> sendMessage({required String email}) =>
      sendEmailHandler.sendMessage(email: email);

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
