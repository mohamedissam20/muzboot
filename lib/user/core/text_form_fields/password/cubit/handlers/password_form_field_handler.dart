import '../password_form_field_cubit.dart';

class PasswordFormFieldHandler {
  final PasswordFormFieldCubit cubit;

  PasswordFormFieldHandler(this.cubit);

  void onFieldChange() {
    if (cubit.isClosed) return;
    if (!cubit.isFirstTime) {
      if (cubit.formKey.currentState != null) {
        if (cubit.formKey.currentState!.validate()) {
          cubit.emit(cubit.state.copyWith(isValidField: true));
        } else {
          cubit.emit(cubit.state.copyWith(isValidField: false));
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if (cubit.isClosed) return;
    if (cubit.isFirstTime) cubit.isFirstTime = false;

    cubit.emit(
      cubit.state.copyWith(
        isValidField: false,
        shakeRevision: cubit.state.shakeRevision + 1,
      ),
    );
  }

  void passwordVisibilityToggle() {
    if (cubit.isClosed) return;
    cubit.emit(
      cubit.state.copyWith(isVisiblePassword: !cubit.state.isVisiblePassword),
    );
  }
}
