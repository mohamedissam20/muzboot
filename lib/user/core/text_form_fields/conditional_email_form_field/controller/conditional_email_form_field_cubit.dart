import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/authentication/check_email_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'conditional_email_form_field_states.dart';
import 'handlers/conditional_email_form_field_handler.dart';

enum EmailExistenceCheckResult { exists, doesNotExist, invalid, failed }

bool shouldNavigateToEmailVerification({
  required EmailExistenceCheckResult checkResult,
  required bool isEmailShouldBeExists,
}) {
  return switch (checkResult) {
    EmailExistenceCheckResult.exists => isEmailShouldBeExists,
    EmailExistenceCheckResult.doesNotExist => !isEmailShouldBeExists,
    EmailExistenceCheckResult.invalid ||
    EmailExistenceCheckResult.failed => false,
  };
}

class ConditionalEmailFormFieldCubit
    extends Cubit<ConditionalEmailFormFieldStates> {
  final CheckEmailExistenceUseCase checkEmailExistenceUseCase;
  late final ConditionalEmailFormFieldHandler conditionalEmailFormFieldHandler;

  ConditionalEmailFormFieldCubit({required this.checkEmailExistenceUseCase})
    : super(ConditionalEmailFormFieldStates.initial()) {
    conditionalEmailFormFieldHandler = ConditionalEmailFormFieldHandler(this);
  }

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
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    checkEmailExistenceCancelToken?.cancel();
    await super.close();
  }

  void onFieldChange() => conditionalEmailFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() =>
      conditionalEmailFormFieldHandler.onSubmitInvalidForm();

  Future<EmailExistenceCheckResult> isEmailExists({
    required VoidCallback startVerifying,
    required bool isEmailShouldBeExists,
  }) => conditionalEmailFormFieldHandler.isEmailExists(
    startVerifying: startVerifying,
    isEmailShouldBeExists: isEmailShouldBeExists,
  );
}
