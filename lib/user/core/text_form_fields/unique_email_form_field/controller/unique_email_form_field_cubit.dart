import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../features/authentication/check_email_and_send_verification/domain/domain.dart';
import 'unique_email_form_field_states.dart';
import 'handlers/unique_email_form_field_handler.dart';

enum EmailExistenceCheckResult { exists, doesNotExist, invalid, failed }

class UniqueEmailFormFieldCubit
    extends Cubit<UniqueEmailFormFieldStates> {
  final CheckEmailExistenceUseCase checkEmailExistenceUseCase;
  late final UniqueEmailFormFieldHandler uniqueEmailFormFieldHandler;

  UniqueEmailFormFieldCubit({required this.checkEmailExistenceUseCase})
    : super(UniqueEmailFormFieldStates.initial()) {
    uniqueEmailFormFieldHandler = UniqueEmailFormFieldHandler(this);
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
  void emit(UniqueEmailFormFieldStates state) {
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

  void onFieldChange() => uniqueEmailFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() =>
      uniqueEmailFormFieldHandler.onSubmitInvalidForm();

  Future<EmailExistenceCheckResult> isEmailExists({
    required VoidCallback startVerifying,
    required bool isEmailShouldBeExists,
  }) => uniqueEmailFormFieldHandler.isEmailExists(
    startVerifying: startVerifying,
    isEmailShouldBeExists: isEmailShouldBeExists,
  );
}
