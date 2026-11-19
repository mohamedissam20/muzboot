import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'handlers/name_form_field_handler.dart';
import 'name_form_field_states.dart';

class NameFormFieldCubit extends Cubit<NameFormFieldStates> {
  late final NameFormFieldHandler nameFormFieldHandler;

  NameFormFieldCubit() : super(NameFormFieldStates.initial()) {
    nameFormFieldHandler = NameFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  @override
  void emit(NameFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    focusNode.dispose();
    controller.dispose();
    await super.close();
  }

  void onFieldChange() => nameFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() => nameFormFieldHandler.onSubmitInvalidForm();
}
