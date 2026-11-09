import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'handlers/login_handler.dart';
import 'handlers/continue_as_guest_handler.dart';
import 'register_states.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CleanupOrphanedAuthAccountUseCase cleanupOrphanedAuthAccountUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;
  final AppCubit appCubit;

  StreamSubscription<EmailFormFieldWithVerificationButtonStates>?
  _emailStateSubscription;

  // Child Cubits (accessed by handlers)
  final EmailFormFieldCubit emailFormFieldCubit;
  final PasswordFormFieldCubit passwordFormFieldCubit;
  final EmailFormFieldWithVerificationButtonCubit
  emailFormFieldWithVerificationButtonCubit;

  bool performTheAnimation = true;

  late final LoginHandler loginHandler;
  late final ContinueAsGuestHandler continueAsGuestHandler;

  RegisterCubit({
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.cleanupOrphanedAuthAccountUseCase,
    required this.persistRememberMePreferenceUseCase,
    required this.appCubit,
    required this.emailFormFieldCubit,
    required this.passwordFormFieldCubit,
    required this.emailFormFieldWithVerificationButtonCubit,
  }) : super(RegisterStates.initial()) {
    loginHandler = LoginHandler(
      this,
      loginWithEmailAndPasswordUseCase: loginWithEmailAndPasswordUseCase,
      getUserUseCase: getUserUseCase,
      getLikesUseCase: getLikesUseCase,
      cleanupOrphanedAuthAccountUseCase: cleanupOrphanedAuthAccountUseCase,
      persistRememberMePreferenceUseCase: persistRememberMePreferenceUseCase,
    );
    continueAsGuestHandler = ContinueAsGuestHandler(
      this,
      appCubit: appCubit,
      persistRememberMePreferenceUseCase: persistRememberMePreferenceUseCase,
    );
    _emailStateSubscription = emailFormFieldWithVerificationButtonCubit.stream
        .listen(_emailStateListener);
  }

  @override
  void emit(RegisterStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    loginHandler.dispose();
    final closeFuture = super.close();
    await _emailStateSubscription?.cancel();
    _emailStateSubscription = null;
    await emailFormFieldCubit.close();
    await passwordFormFieldCubit.close();
    await emailFormFieldWithVerificationButtonCubit.close();
    await closeFuture;
  }

  void _emailStateListener(
    EmailFormFieldWithVerificationButtonStates emailState,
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

  void remindMeLater(bool? value) {
    if (state.startLoading || value == null) return;
    emit(state.copyWith(remindMe: value));
  }

  Future<void> login() => loginHandler.login();

  Future<void> continueAsGuest() => continueAsGuestHandler.continueAsGuest();
}
