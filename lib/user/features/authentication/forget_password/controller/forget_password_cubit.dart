import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'forget_password_states.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  ForgetPasswordCubit() : super(ForgetPasswordStates.initial()) {
    emailCubit.stream.listen(emailStateListener);
  }

  EmailFormFieldWithVerificationButtonCubit emailCubit = user_di
      .sl<EmailFormFieldWithVerificationButtonCubit>();

  @override
  void emit(ForgetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    emailCubit.close();
    return super.close();
  }

  void emailStateListener(
    EmailFormFieldWithVerificationButtonStates emailState,
  ) {
    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      emit(
        SuccessfulState(
          previousState: state,
          email: emailCubit.emailFormFieldCubit.controller.text.trim(),
        ),
      );
    }
  }
}
