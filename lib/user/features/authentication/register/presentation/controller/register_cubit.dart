import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';

import 'handlers/login_handler.dart';
import 'relied_cubits.dart';
import 'register_states.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginUseCase loginUseCase;

  // Child Cubits (accessed by handlers)
  final EmailFormFieldCubit uniqueEmailFormFieldCubit;
  final PasswordFormFieldCubit passwordFormFieldCubit;
  final PasswordFormFieldCubit signUpPasswordFormFieldCubit;
  final PasswordFormFieldCubit confirmSignUpPasswordFormFieldCubit;
  final UniqueEmailFormFieldWithVerificationButtonCubit
  uniqueEmailFormFieldWithVerificationButtonCubit;

  bool shouldAnimateSignIn = true;
  bool shouldAnimateSignUp = true;

  bool get performTheAnimation => shouldAnimateSignIn || shouldAnimateSignUp;

  late final LoginHandler loginHandler;

  RegisterCubit({
    required this.loginUseCase,
    required this.uniqueEmailFormFieldCubit,
    required this.passwordFormFieldCubit,
    required this.signUpPasswordFormFieldCubit,
    required this.confirmSignUpPasswordFormFieldCubit,
    required this.uniqueEmailFormFieldWithVerificationButtonCubit,
  }) : super(RegisterStates.initial()) {
    loginHandler = LoginHandler(this, loginUseCase: loginUseCase);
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
    await passwordFormFieldCubit.close();
    await signUpPasswordFormFieldCubit.close();
    await confirmSignUpPasswordFormFieldCubit.close();
    await uniqueEmailFormFieldWithVerificationButtonCubit.close();
    await closeFuture;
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
