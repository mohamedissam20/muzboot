import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/presentation/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'forget_password_states.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  ForgetPasswordCubit() : super(ForgetPasswordStates.initial());

  ConditionalEmailFormFieldCubit emailCubit = user_di.sl<ConditionalEmailFormFieldCubit>();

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

  Future<void> check() async {
    if (!await emailCubit.isEmailExists(startVerifying: () => emit(state.copyWith(startLoading: true)), isEmailShouldBeExists: true)) {
      emit(state.copyWith(startLoading: false));
      return;
    }
    emit(SuccessfulState(previousState: state, email: emailCubit.controller.text.trim()));
  }
}
