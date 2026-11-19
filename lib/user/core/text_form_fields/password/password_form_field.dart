import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import '../../utils/color_manager.dart';
import 'cubit/password_form_field_cubit.dart';
import 'cubit/password_form_field_states.dart';

class PasswordFormField extends StatelessWidget {
  final PasswordFormFieldCubit cubit;
  final bool isEnabled;
  final bool isConfirmPassword;
  final bool hasLabel;
  final TextEditingController? matchWithController;
  final String mismatchErrorText;

  const PasswordFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.isConfirmPassword,
    required this.hasLabel,
    this.matchWithController,
    this.mismatchErrorText = "password and confirm password must be the same",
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
                          cursorColor: SharedFieldComponents.cursorColor(
                            context: visibilityIconBuilderContext,
                          ),
                          cursorHeight: SharedFieldComponents.cursorHeight,
                          keyboardType: TextInputType.visiblePassword,
                          textCapitalization: TextCapitalization.none,
                          autocorrect: false,
                          enableSuggestions: false,
                          obscureText: !isVisiblePassword,
                          textInputAction: TextInputAction.next,
                          validator: (String? value) {
                            if (value == null ||
                                value.isEmpty ||
                                value.trim().isEmpty) {
                              return "${isConfirmPassword ? "Confirm Password" : "password"} can't be empty";
                            }
                            if (value.length < 6) {
                              return "${isConfirmPassword ? "Confirm Password" : "password"} length can't be < 6";
                            }
                            if (isConfirmPassword &&
                                matchWithController != null &&
                                value != matchWithController!.text) {
                              return mismatchErrorText;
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
                            labelText: hasLabel
                                ? isConfirmPassword
                                      ? 'Confirm password'
                                      : 'Password'
                                : null,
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
                            suffixIcon: IconButton(
                              tooltip: isVisiblePassword
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: cubit.passwordVisibilityToggle,
                              icon: Icon(
                                isVisiblePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20.r,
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
