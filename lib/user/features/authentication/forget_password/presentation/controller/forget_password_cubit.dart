import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'relied_cubits.dart';
import 'forget_password_states.dart';
import 'handlers/forget_password_handler.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  final UniqueEmailFormFieldWithVerificationButtonCubit emailCubit;
  late final StreamSubscription<UniqueEmailFormFieldWithVerificationButtonStates>
  emailStateSubscription;
  late final ForgetPasswordHandler forgetPasswordHandler;

  ForgetPasswordCubit({required this.emailCubit})
    : super(ForgetPasswordStates.initial()) {
    forgetPasswordHandler = ForgetPasswordHandler(this);
    emailStateSubscription = emailCubit.stream.listen(
      forgetPasswordHandler.handleEmailState,
    );
  }

  @override
  void emit(ForgetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await emailStateSubscription.cancel();
    await emailCubit.close();
    await super.close();
  }
}
