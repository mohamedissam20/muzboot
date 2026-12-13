import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'age_form_field_states.dart';

class AgeFormFieldCubit extends Cubit<AgeFormFieldStates> {
  AgeFormFieldCubit() : super(AgeFormFieldStates.initial());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();

  bool isFirstTime = true;

  @override
  void emit(AgeFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() {
    if (isClosed || isFirstTime) return;

    final bool isValid = formKey.currentState?.validate() ?? false;
    emit(state.copyWith(isValidField: isValid));
  }

  void onSubmitInvalidForm() {
    if (isClosed) return;
    isFirstTime = false;

    final bool isValid = formKey.currentState?.validate() ?? false;
    emit(
      state.copyWith(
        isValidField: isValid,
        shakeRevision: state.shakeRevision + 1,
      ),
    );
  }
}
