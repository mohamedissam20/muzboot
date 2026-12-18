import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';

import 'cubit/password_form_field_cubit.dart';
import 'cubit/password_form_field_states.dart';

class PasswordFormField extends StatelessWidget {
  final PasswordFormFieldCubit cubit;
  final bool isEnabled;
  final bool isConfirmPassword;
  final bool hasLabel;
  final String passwordLabel;
  final String confirmPasswordLabel;
  final String passwordValidationLabel;
  final String confirmPasswordValidationLabel;
  final TextEditingController? matchWithController;
  final String mismatchErrorText;
  final VoidCallback? onValueChanged;
  final FocusNode? nextFocusNode;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  const PasswordFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.isConfirmPassword,
    required this.hasLabel,
    this.passwordLabel = 'Password',
    this.confirmPasswordLabel = 'Confirm password',
    this.passwordValidationLabel = 'password',
    this.confirmPasswordValidationLabel = 'Confirm Password',
    this.matchWithController,
    this.mismatchErrorText = "password and confirm password must be the same",
    this.onValueChanged,
    this.nextFocusNode,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            PasswordFormFieldCubit,
            PasswordFormFieldStates,
            ({bool isValidField, int shakeRevision})
          >(
            selector: (PasswordFormFieldStates state) => (
              isValidField: state.isValidField,
              shakeRevision: state.shakeRevision,
            ),
            builder:
                (
                  BuildContext passwordContext,
                  ({bool isValidField, int shakeRevision}) state,
                ) {
                  final bool isValidField = state.isValidField;
                  return ShakeWidget(
                    shakeRevision: state.shakeRevision,
                    child: Form(
                      key: cubit.formKey,
                      child:
                          BlocSelector<
                            PasswordFormFieldCubit,
                            PasswordFormFieldStates,
                            bool
                          >(
                            selector: (PasswordFormFieldStates state) =>
                                state.isVisiblePassword,
                            builder:
                                (
                                  BuildContext visibilityIconBuilderContext,
                                  bool isVisiblePassword,
                                ) => TextFormField(
                                  controller: cubit.controller,
                                  focusNode: cubit.focusNode,
                                  textAlignVertical:
                                      SharedFieldComponents.textAlignVertical,
                                  style: SharedFieldComponents.fieldStyle(
                                    context: visibilityIconBuilderContext,
                                    isValidField: isValidField,
                                  ),
                                  cursorColor:
                                      SharedFieldComponents.cursorColor(
                                        context: visibilityIconBuilderContext,
                                      ),
                                  cursorHeight:
                                      SharedFieldComponents.cursorHeight,
                                  keyboardType: TextInputType.visiblePassword,
                                  textCapitalization: TextCapitalization.none,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  obscureText: !isVisiblePassword,
                                  textInputAction: textInputAction,
                                  onFieldSubmitted: (String value) {
                                    nextFocusNode?.requestFocus();
                                    onSubmitted?.call();
                                  },
                                  validator: (String? value) {
                                    final String fieldValidationLabel =
                                        isConfirmPassword
                                        ? confirmPasswordValidationLabel
                                        : passwordValidationLabel;
                                    if (value == null ||
                                        value.isEmpty ||
                                        value.trim().isEmpty) {
                                      return "$fieldValidationLabel can't be empty";
                                    }
                                    if (value.length < 6) {
                                      return "$fieldValidationLabel length can't be < 6";
                                    }
                                    if (isConfirmPassword &&
                                        matchWithController != null &&
                                        value != matchWithController!.text) {
                                      return mismatchErrorText;
                                    }
                                    return null;
                                  },
                                  onChanged: (String changedValue) {
                                    cubit.onFieldChange();
                                    onValueChanged?.call();
                                  },
                                  enabled: isEnabled,
                                  inputFormatters: const [],
                                  decoration: SharedFieldComponents.decoration(
                                    context: visibilityIconBuilderContext,
                                    isValidField: isValidField,
                                    isEnabled: isEnabled,
                                    labelText: hasLabel
                                        ? isConfirmPassword
                                              ? confirmPasswordLabel
                                              : passwordLabel
                                        : null,
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      size: 18.r,
                                      color: SharedFieldComponents.iconColor(
                                        context: visibilityIconBuilderContext,
                                        isValidField: isValidField,
                                      ),
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: isVisiblePassword
                                          ? 'Hide password'
                                          : 'Show password',
                                      onPressed: cubit.passwordVisibilityToggle,
                                      icon: Icon(
                                        isVisiblePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        size: 18.r,
                                        color: SharedFieldComponents.iconColor(
                                          context: visibilityIconBuilderContext,
                                          isValidField: isValidField,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                    ),
                  );
                },
          ),
    );
  }
}
