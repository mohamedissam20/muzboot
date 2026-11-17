import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';
import 'handlers/login_handler.dart';
import 'relied_cubits.dart';
import 'register_states.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginUseCase loginUseCase;

  StreamSubscription<UniqueEmailFormFieldWithVerificationButtonStates>?
  emailStateSubscription;

  // Child Cubits (accessed by handlers)
  final EmailFormFieldCubit uniqueEmailFormFieldCubit;
  final PasswordFormFieldCubit passwordFormFieldCubit;
  final UniqueEmailFormFieldWithVerificationButtonCubit
  uniqueEmailFormFieldWithVerificationButtonCubit;

  bool performTheAnimation = true;

  late final LoginHandler loginHandler;

  RegisterCubit({
    required this.loginUseCase,
    required this.uniqueEmailFormFieldCubit,
    required this.passwordFormFieldCubit,
    required this.uniqueEmailFormFieldWithVerificationButtonCubit,
  }) : super(RegisterStates.initial()) {
    loginHandler = LoginHandler(this, loginUseCase: loginUseCase);
    emailStateSubscription = uniqueEmailFormFieldWithVerificationButtonCubit.stream
        .listen(emailStateListener);
  }

  @override
  void emit(RegisterStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    loginHandler.dispose();
    final Future<void> closeFuture = super.close();
    await emailStateSubscription?.cancel();
    emailStateSubscription = null;
    await uniqueEmailFormFieldCubit.close();
    await passwordFormFieldCubit.close();
    await uniqueEmailFormFieldWithVerificationButtonCubit.close();
    await closeFuture;
  }

  void emailStateListener(
    UniqueEmailFormFieldWithVerificationButtonStates emailState,
  ) {
    if (isClosed) return;

    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      emit(state.copyWith(startLoading: false));
    }
  }

  // --- Forwarding Methods to Handlers ---

  void tapsToggle({required int selectedIndex}) {
    if (state.startLoading || (selectedIndex != 0 && selectedIndex != 1)) {
      return;
    }
    if (selectedIndex == state.selectedIndex) return;
    emit(state.copyWith(selectedIndex: selectedIndex));
  }

  void setRememberMe(bool? value) {
    if (state.startLoading || value == null) return;
    emit(state.copyWith(rememberMe: value));
  }

  Future<void> login() => loginHandler.login();
}
