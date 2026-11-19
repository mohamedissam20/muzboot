import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_states.dart';

import 'handlers/conditional_name_form_field_handler.dart';

class ConditionalNameFormFieldCubit
    extends Cubit<ConditionalNameFormFieldStates> {
  late final ConditionalNameFormFieldHandler conditionalNameFormFieldHandler;

  ConditionalNameFormFieldCubit()
    : super(ConditionalNameFormFieldStates.initial()) {
    conditionalNameFormFieldHandler = ConditionalNameFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsName;

  @override
  void emit(ConditionalNameFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() => conditionalNameFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() => conditionalNameFormFieldHandler.onSubmitInvalidForm();
}
