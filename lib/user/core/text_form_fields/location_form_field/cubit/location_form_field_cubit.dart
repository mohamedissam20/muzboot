import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'handlers/location_form_field_handler.dart';
import 'location_form_field_states.dart';

class LocationFormFieldCubit extends Cubit<LocationFormFieldStates> {
  late final LocationFormFieldHandler locationFormFieldHandler;

  LocationFormFieldCubit() : super(LocationFormFieldStates.initial()) {
    locationFormFieldHandler = LocationFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  @override
  void emit(LocationFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() => locationFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() => locationFormFieldHandler.onSubmitInvalidForm();

  void correctFormFieldColor() => locationFormFieldHandler.correctFormFieldColor();
}
