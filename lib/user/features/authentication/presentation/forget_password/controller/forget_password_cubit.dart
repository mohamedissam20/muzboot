import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/text_form_fields/forget_password_email/cubit/forget_password_email_cubit.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/check_email_existing_use_case.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'forget_password_states.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordStates> {
  final CheckEmailExistingUseCase checkEmailExistingUseCase;
  ForgetPasswordCubit({required this.checkEmailExistingUseCase})
    : super(ForgetPasswordStates.initial());

  ForgetPasswordEmailCubit emailCubit = user_di.sl<ForgetPasswordEmailCubit>();
  CancelToken? cancelToken;

  @override
  void emit(ForgetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelToken?.cancel();
    emailCubit.close();
    return super.close();
  }

  Future<bool> checkEmail() async {
    if (emailCubit.formKey.currentState != null) {
      if (emailCubit.formKey.currentState!.validate()) {
        emit(state.copyWith(startLoading: true));
        cancelToken = CancelToken();

        final Either<Failure, bool> checkResult =
            await checkEmailExistingUseCase.call(
              email: emailCubit.controller.text.trim(),
              cancelToken: cancelToken!,
            );

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return false;
          },
          (bool isExisted) {
            if (isExisted) {
              return true;
            } else {
              emailCubit.isExistsEmail = false;
              if (!emailCubit.formKey.currentState!.validate()) {
                emailCubit.onSubmitInvalidForm();
              }
              return false;
            }
          },
        );
      } else {
        emailCubit.onSubmitInvalidForm();
        return false;
      }
    } else {
      showToast(text: 'something went error', state: ToastStates.error);
      return false;
    }
  }

  void check() async {
    if (!await checkEmail()) return emit(state.copyWith(startLoading: false));
    emit(
      SuccessfulState(
        previousState: state,
        email: emailCubit.controller.text.trim(),
      ),
    );
  }
}
