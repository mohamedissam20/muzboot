import 'package:flutter_bloc/flutter_bloc.dart';

import '../../check_email_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';
import 'handlers/reset_password_handler.dart';
import 'reset_password_states.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordStates> {
  final SendResetPasswordEmailUseCase sendResetPasswordEmailUseCase;

  late final ResetPasswordHandler resetPasswordHandler;

  ResetPasswordCubit({required this.sendResetPasswordEmailUseCase})
    : super(ResetPasswordStates.initial()) {
    resetPasswordHandler = ResetPasswordHandler(
      this,
      sendResetPasswordEmailUseCase: sendResetPasswordEmailUseCase,
    );
  }

  @override
  void emit(ResetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    resetPasswordHandler.dispose();
    await super.close();
  }

  Future<void> sendResetPasswordMessage({required String email}) =>
      resetPasswordHandler.sendResetPasswordMessage(email: email);
}
