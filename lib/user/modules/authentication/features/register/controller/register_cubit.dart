import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/core/failures/authentication_failures.dart';

import '../../../../../core/router/animations/route_animation_flags.dart';
import 'register_states.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  static const int signInIndex = 0;
  static const int signUpIndex = 1;

  final EmailFormFieldCubit emailCubit;
  final PasswordFormFieldCubit passwordCubit;
  final EmailFormFieldCubit signUpEmailCubit;
  final PasswordFormFieldCubit signUpPasswordCubit;
  final PasswordFormFieldCubit confirmPasswordCubit;

  final SignInWithEmailAndPasswordUseCase signInWithEmailAndPasswordUseCase;
  final SignUpWithEmailAndPasswordUseCase signUpWithEmailAndPasswordUseCase;
  final SignInAnonymouslyUseCase signInAnonymouslyUseCase;

  CancelToken? requestCancelToken;

  RegisterCubit({required this.emailCubit, required this.passwordCubit, required this.signUpEmailCubit, required this.signUpPasswordCubit, required this.confirmPasswordCubit, required this.signInWithEmailAndPasswordUseCase, required this.signUpWithEmailAndPasswordUseCase, required this.signInAnonymouslyUseCase}) : super(RegisterStates.initial());

  @override
  void emit(RegisterStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    requestCancelToken?.cancel();
    requestCancelToken = null;

    final Future<void> closeFuture = super.close();
    await emailCubit.close();
    await passwordCubit.close();
    await signUpEmailCubit.close();
    await signUpPasswordCubit.close();
    await confirmPasswordCubit.close();
    await closeFuture;
  }

  void tapsToggle({required int selectedIndex}) {
    if (state.isAnyActionLoading || (selectedIndex != signInIndex && selectedIndex != signUpIndex) || selectedIndex == state.selectedIndex || state is NavigateToHomeScreen || state is NavigateGuestToHomeScreen || state is NavigateToEmailVerificationScreen || state is NavigateBackFromRegisterScreen) {
      return;
    }

    emit(state.copyWith(selectedIndex: selectedIndex));
  }

  void setRememberMe(bool? value) {
    if (state.isAnyActionLoading || value == null || state is NavigateToHomeScreen || state is NavigateGuestToHomeScreen || state is NavigateToEmailVerificationScreen || state is NavigateBackFromRegisterScreen) {
      return;
    }

    emit(state.copyWith(rememberMe: value));
  }

  void onSignUpPasswordChanged() {
    confirmPasswordCubit.revalidatePasswordMatchAfterSubmit();
  }

  // Request a Register pop; in guest mode, slide it down while the previous screen stays still.
  void popRegisterScreen() {
    if (isClosed ||
        state.isAnyActionLoading ||
        state is NavigateToHomeScreen ||
        state is NavigateGuestToHomeScreen ||
        state is NavigateToEmailVerificationScreen ||
        state is NavigateBackFromRegisterScreen) {
      return;
    }
    emit(NavigateBackFromRegisterScreen(previousState: state));
  }

  Future<void> signIn() async {
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeScreen || state is NavigateGuestToHomeScreen || state is NavigateToEmailVerificationScreen || state is NavigateBackFromRegisterScreen) {
      return;
    }
    if (!validateSignInForm()) return;

    final String email = emailCubit.controller.text.trim();
    final String password = passwordCubit.controller.text;

    emit(state.copyWith(isSigningIn: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, AuthenticationUserEntity> result;
    try {
      result = await signInWithEmailAndPasswordUseCase.call(email: email, password: password, rememberMe: state.rememberMe, cancelToken: requestCancelToken!);
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a sign-in failure'));
      emit(state.copyWith(isSigningIn: false));
      final String failureMessage = failure is InvalidCredentialFailure
          ? '${failure.message}, or the email is not confirmed.'
          : failure.message;
      showToast(text: failureMessage, state: ToastStates.error);
      return;
    }

    final AuthenticationUserEntity authenticationUserEntity = result.getOrElse(() => throw StateError('Expected a signed-in authentication user'));
    emit(NavigateToHomeScreen(previousState: state, authenticationUserEntity: authenticationUserEntity));
  }

  Future<void> signUp() async {
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeScreen || state is NavigateGuestToHomeScreen || state is NavigateToEmailVerificationScreen || state is NavigateBackFromRegisterScreen) {
      return;
    }
    if (!validateSignUpForm()) return;

    final String email = signUpEmailCubit.controller.text.trim();
    final String password = signUpPasswordCubit.controller.text;

    emit(state.copyWith(isCreatingAccount: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final String registrationAttemptId = createRegistrationAttemptId();
    final Either<Failure, Unit> result;
    try {
      result = await signUpWithEmailAndPasswordUseCase.call(email: email, password: password, registrationAttemptId: registrationAttemptId, cancelToken: requestCancelToken!);
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected an account-creation failure'));
      emit(state.copyWith(isCreatingAccount: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    result.getOrElse(() => throw StateError('Expected successful account creation'));
    emit(NavigateToEmailVerificationScreen(previousState: state, email: email, registrationAttemptId: registrationAttemptId));
  }

  Future<void> continueAsGuest() async {
    if (isClosed || state.isAnyActionLoading || state is NavigateToHomeScreen || state is NavigateGuestToHomeScreen || state is NavigateToEmailVerificationScreen || state is NavigateBackFromRegisterScreen) {
      return;
    }

    emit(state.copyWith(isContinuingAsGuest: true));
    requestCancelToken?.cancel();
    requestCancelToken = CancelToken();

    final Either<Failure, Unit> result;
    try {
      result = await signInAnonymouslyUseCase.call(cancelToken: requestCancelToken!);
    } finally {
      requestCancelToken?.cancel();
      requestCancelToken = null;
    }

    if (isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a guest sign-in failure'));
      emit(state.copyWith(isContinuingAsGuest: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    result.getOrElse(() => throw StateError('Expected successful guest sign-in'));
    emit(NavigateGuestToHomeScreen(previousState: state));
  }

  void stopLoading() {
    if (isClosed || !state.isAnyActionLoading) return;

    emit(
      state.copyWith(
        isSigningIn: false,
        isCreatingAccount: false,
        isContinuingAsGuest: false,
      ),
    );
  }

  bool validateSignInForm() {
    final FormState? emailFormState = emailCubit.formKey.currentState;
    final FormState? passwordFormState = passwordCubit.formKey.currentState;
    if (emailFormState == null || passwordFormState == null) return false;

    bool areAllFieldsValid = true;
    if (!emailFormState.validate()) {
      emailCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!passwordFormState.validate()) {
      passwordCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }

    return areAllFieldsValid && !isClosed;
  }

  bool validateSignUpForm() {
    final FormState? emailFormState = signUpEmailCubit.formKey.currentState;
    final FormState? passwordFormState = signUpPasswordCubit.formKey.currentState;
    final FormState? confirmPasswordFormState = confirmPasswordCubit.formKey.currentState;
    if (emailFormState == null || passwordFormState == null || confirmPasswordFormState == null) {
      return false;
    }

    bool areAllFieldsValid = true;
    if (!emailFormState.validate()) {
      signUpEmailCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!passwordFormState.validate()) {
      signUpPasswordCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!confirmPasswordFormState.validate()) {
      confirmPasswordCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (signUpPasswordCubit.controller.text != confirmPasswordCubit.controller.text) {
      areAllFieldsValid = false;
    }

    return areAllFieldsValid && !isClosed;
  }

  String createRegistrationAttemptId() {
    final Random secureRandom = Random.secure();
    final List<int> bytes = List<int>.generate(24, (int index) => secureRandom.nextInt(256));
    return bytes.map((int byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}
