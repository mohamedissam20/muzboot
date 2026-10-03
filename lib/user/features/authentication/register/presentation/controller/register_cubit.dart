import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_without_document_use_case.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'handlers/login_handler.dart';
import 'register_states.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final LoginWithoutDocumentUseCase loginWithoutDocumentUseCase;

  StreamSubscription<EmailFormFieldWithVerificationButtonStates>? _emailStateSubscription;

  // Child Cubits (accessed by handlers)
  final EmailFormFieldCubit emailFormFieldCubit = user_di.sl<EmailFormFieldCubit>();
  final PasswordFormFieldCubit passwordFormFieldCubit = user_di.sl<PasswordFormFieldCubit>();
  final EmailFormFieldWithVerificationButtonCubit emailFormFieldWithVerificationButtonCubit =
      user_di.sl<EmailFormFieldWithVerificationButtonCubit>();

  bool performTheAnimation = true;

  late final LoginHandler loginHandler;

  RegisterCubit({
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.loginWithoutDocumentUseCase,
  }) : super(RegisterStates.initial()) {
    loginHandler = LoginHandler(
      this,
      loginWithEmailAndPasswordUseCase: loginWithEmailAndPasswordUseCase,
      getUserUseCase: getUserUseCase,
      getLikesUseCase: getLikesUseCase,
      loginWithoutDocumentUseCase: loginWithoutDocumentUseCase,
    );
    _emailStateSubscription = emailFormFieldWithVerificationButtonCubit.stream.listen(
      _emailStateListener,
    );
  }

  @override
  void emit(RegisterStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    _emailStateSubscription?.cancel();
    loginHandler.dispose();
    await emailFormFieldCubit.close();
    await passwordFormFieldCubit.close();
    await emailFormFieldWithVerificationButtonCubit.close();
    await super.close();
  }

  void _emailStateListener(EmailFormFieldWithVerificationButtonStates emailState) {
    if (isClosed) return;

    if (emailState.emailVerificationStatus == EmailVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus == EmailVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus == EmailVerificationStatus.verified) {
      emit(state.copyWith(startLoading: false));
    }
  }

  // --- Forwarding Methods to Handlers ---

  void tapsToggle({required int selectedIndex}) {
    performTheAnimation = false;
    emit(state.copyWith(selectedIndex: selectedIndex));
  }

  void remindMeLater(value) => emit(state.copyWith(remindMe: value));

  Future<void> login() => loginHandler.login();
}
