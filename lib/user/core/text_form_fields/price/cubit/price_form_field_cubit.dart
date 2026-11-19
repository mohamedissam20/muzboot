import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/price/cubit/price_form_field_states.dart';

import 'handlers/price_form_field_handler.dart';

class PriceFormFieldCubit extends Cubit<PriceFormFieldStates> {
  late final PriceFormFieldHandler priceFormFieldHandler;

  PriceFormFieldCubit() : super(PriceFormFieldStates.initial()) {
    priceFormFieldHandler = PriceFormFieldHandler(this);
  }

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  @override
  void emit(PriceFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    await super.close();
  }

  void onFieldChange() => priceFormFieldHandler.onFieldChange();

  void onSubmitInvalidForm() => priceFormFieldHandler.onSubmitInvalidForm();
}
