import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/presentation.dart'
    show
        EmailFormFieldWithVerificationButtonCubit,
        EmailFormFieldWithVerificationButtonStates;
import 'package:shopping/user/injection_container.dart' as user_di;

import 'forget_password_states.dart';
import 'handlers/forget_password_handler.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  late final StreamSubscription<EmailFormFieldWithVerificationButtonStates>
      _emailStateSubscription;
  late final ForgetPasswordHandler forgetPasswordHandler;

  ForgetPasswordCubit() : super(ForgetPasswordStates.initial()) {
    forgetPasswordHandler = ForgetPasswordHandler(this);
    _emailStateSubscription = emailCubit.stream.listen(
      forgetPasswordHandler.handleEmailState,
    );
  }

  EmailFormFieldWithVerificationButtonCubit emailCubit = user_di
      .sl<EmailFormFieldWithVerificationButtonCubit>();

  @override
  void emit(ForgetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    _emailStateSubscription.cancel();
    await emailCubit.close();
    await super.close();
  }

  void emailStateListener(
    EmailFormFieldWithVerificationButtonStates emailState,
  ) => forgetPasswordHandler.handleEmailState(emailState);
}
