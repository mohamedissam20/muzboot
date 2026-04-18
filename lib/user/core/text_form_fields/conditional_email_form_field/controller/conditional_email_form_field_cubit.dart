import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../../../components/toast.dart';
import '../../../failures/failure_abstract_class.dart';
import '../../../features/email_check_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'conditional_email_form_field_states.dart';
import 'package:shopping/user/core/utils/is_valid_email.dart';

class ConditionalEmailFormFieldCubit
    extends Cubit<ConditionalEmailFormFieldStates> {
  final CheckEmailExistenceUseCase checkEmailExistenceUseCase;

  ConditionalEmailFormFieldCubit({required this.checkEmailExistenceUseCase})
    : super(ConditionalEmailFormFieldStates.initial());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsEmail;

  bool isValidEmailFormat = false;

  CancelToken? checkEmailExistenceCancelToken;

  @override
  void emit(ConditionalEmailFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    controller.dispose();
    focusNode.dispose();
    return super.close();
  }

  void onFieldChange() {
    isValidEmailFormat = isValidEmail(email: controller.text.trim());
    if (!isFirstTime) {
      if (formKey.currentState != null) {
        if (formKey.currentState!.validate()) {
          emit(state.copyWith(isValidField: true));
        } else {
          emit(state.copyWith(isValidField: false));
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if (isFirstTime) isFirstTime = false;

    shake = true;
    emit(state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shake = false;
    });
  }

  Future<bool> isEmailExists({
    required VoidCallback startVerifying,
    required bool isEmailShouldBeExists,
  }) async {
    if (formKey.currentState != null) {
      if (formKey.currentState!.validate()) {
        startVerifying();
        checkEmailExistenceCancelToken = CancelToken();

        final Either<Failure, bool> checkResult =
            await checkEmailExistenceUseCase.call(
              email: controller.text.trim(),
              cancelToken: checkEmailExistenceCancelToken!,
            );

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return false;
          },
          (bool isExisted) {
            if (isExisted) {
              if (!isEmailShouldBeExists) {
                isExistsEmail = true;
                if (!formKey.currentState!.validate()) {
                  onSubmitInvalidForm();
                }
              }
              return true;
            } else {
              if (isEmailShouldBeExists) {
                isExistsEmail = false;
                if (!formKey.currentState!.validate()) {
                  onSubmitInvalidForm();
                }
              }
              return false;
            }
          },
        );
      } else {
        onSubmitInvalidForm();
        return false;
      }
    } else {
      showToast(text: 'something went error', state: ToastStates.error);
      return false;
    }
  }
}
