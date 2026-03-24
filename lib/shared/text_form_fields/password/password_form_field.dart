import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/text_form_fields/shared_field_components.dart';
import '../../utils/color_manager.dart';
import 'cubit/password_form_field_cubit.dart';
import 'cubit/password_form_field_states.dart';

class PasswordFormField extends StatelessWidget {
  final PasswordFormFieldCubit cubit;
  final bool isEnabled;
  final bool isConfirmPassword;

  const PasswordFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.isConfirmPassword,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<PasswordFormFieldCubit, PasswordFormFieldStates, bool>(
        selector: (PasswordFormFieldStates state) => state.isValidField,
        builder: (BuildContext passwordContext, bool isValidField) {
          return ShakeWidget(
            shake: cubit.shake,
            child: Form(
              key: cubit.formKey,
              child: BlocSelector<PasswordFormFieldCubit, PasswordFormFieldStates, bool>(
                selector: (PasswordFormFieldStates state) => state.isVisiblePassword,
                builder: (BuildContext visibilityIconBuilderContext, bool isVisiblePassword) => TextFormField(
                  controller: cubit.controller,
                  focusNode: cubit.focusNode,
                  textAlignVertical: SharedFieldComponents.textAlignVertical,
                  style: SharedFieldComponents.fieldStyle(
                    context: visibilityIconBuilderContext,
                    isValidField: isValidField,
                  ),
                  cursorColor: SharedFieldComponents.cursorColor(
                    context: visibilityIconBuilderContext,
                  ),
                  cursorHeight: SharedFieldComponents.cursorHeight,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: !isVisiblePassword,
                  textInputAction: TextInputAction.next,
                  validator: (String? value) {
                    if (value == null || value.isEmpty || value.trim().isEmpty) {
                      return "Password can't be empty";
                    }
                    if (value.length < 6) {
                      return "Password length can't be < 6";
                    }
                    return null;
                  },
                  onChanged: (String _) => cubit.onFieldChange(),
                  enabled: isEnabled,
                  inputFormatters: const [],
                  decoration: SharedFieldComponents.decoration(
                    context: visibilityIconBuilderContext,
                    isValidField: isValidField,
                    isEnabled: isEnabled,
                    labelText: isConfirmPassword ? "confirm password" : "password",
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: isValidField
                          ? ColorManager.themeReverseColor(
                              context: visibilityIconBuilderContext,
                            )
                          : ColorManager.error(
                              context: visibilityIconBuilderContext,
                            ),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: () {
                        cubit.passwordVisibilityToggle();
                      },
                      child: Icon(
                        isVisiblePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: isValidField
                            ? ColorManager.themeReverseColor(
                                context: visibilityIconBuilderContext,
                              )
                            : ColorManager.error(
                                context: visibilityIconBuilderContext,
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