import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_states.dart';

import 'handlers/password_form_field_handler.dart';

class PasswordFormFieldCubit extends Cubit<PasswordFormFieldStates> {
  late final PasswordFormFieldHandler passwordFormFieldHandler;

  PasswordFormFieldCubit() : super(PasswordFormFieldStates.initial()) {
    passwordFormFieldHandler = PasswordFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();

  bool isFirstTime = true;

  @override
  void emit(PasswordFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() => passwordFormFieldHandler.onFieldChange();

  void revalidatePasswordMatchAfterSubmit() {
    if (isClosed || isFirstTime) return;

    final String confirmation = controller.text;
    if (confirmation.trim().isEmpty || confirmation.length < 6) return;

    onFieldChange();
  }

  void onSubmitInvalidForm() => passwordFormFieldHandler.onSubmitInvalidForm();

  void passwordVisibilityToggle() =>
      passwordFormFieldHandler.passwordVisibilityToggle();
}
