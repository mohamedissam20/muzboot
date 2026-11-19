import 'package:material_ui/material_ui.dart';

import '../password_form_field_cubit.dart';

class PasswordFormFieldHandler {
  final PasswordFormFieldCubit _cubit;

  PasswordFormFieldHandler(this._cubit);

  void onFieldChange() {
    if (_cubit.isClosed) return;
    if (!_cubit.isFirstTime) {
      if (_cubit.formKey.currentState != null) {
        if (_cubit.formKey.currentState!.validate()) {
          _cubit.emit(_cubit.state.copyWith(isValidField: true));
        } else {
          _cubit.emit(_cubit.state.copyWith(isValidField: false));
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if (_cubit.isClosed) return;
    if (_cubit.isFirstTime) _cubit.isFirstTime = false;

    _cubit.shake = true;
    _cubit.emit(_cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.isClosed) return;
      _cubit.shake = false;
    });
  }

  void passwordVisibilityToggle() {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(isVisiblePassword: !_cubit.state.isVisiblePassword));
  }
}
