import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'email_form_field_states.dart';
import 'handlers/email_form_field_handler.dart';

class EmailFormFieldCubit extends Cubit<EmailFormFieldStates> {
  late final EmailFormFieldHandler emailFormFieldHandler;

  EmailFormFieldCubit() : super(EmailFormFieldStates.initial()) {
    emailFormFieldHandler = EmailFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  @override
  void emit(EmailFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() => emailFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() => emailFormFieldHandler.onSubmitInvalidForm();
}
