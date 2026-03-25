import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_states.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../utils/color_manager.dart';
import '../../utils/email_text_input_formatter.dart';
import '../shared_field_components.dart';

class ConditionalEmailFormField extends StatelessWidget {
  final ConditionalEmailFormFieldCubit cubit;
  final bool isEnabled;
  final String? hintText;
  final String? labelText;

  const ConditionalEmailFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.hintText,
    this.labelText,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            ConditionalEmailFormFieldCubit,
            ConditionalEmailFormFieldStates,
            bool
          >(
            selector: (ConditionalEmailFormFieldStates state) =>
                state.isValidField,
            builder: (BuildContext emailFormBuilderContext, bool isValidField) {
              return ShakeWidget(
                shake: cubit.shake,
                child: Form(
                  key: cubit.formKey,
                  child: TextFormField(
                    controller: cubit.controller,
                    focusNode: cubit.focusNode,
                    textAlignVertical: SharedFieldComponents.textAlignVertical,
                    style: SharedFieldComponents.fieldStyle(
                      context: emailFormBuilderContext,
                      isValidField: isValidField,
                    ),
                    cursorColor: SharedFieldComponents.cursorColor(
                      context: emailFormBuilderContext,
                    ),
                    cursorHeight: SharedFieldComponents.cursorHeight,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (String? value) {
                      if (value == null ||
                          value.isEmpty ||
                          value.trim().isEmpty) {
                        return "Email can't be empty";
                      }
                      if (!EmailValidator.validate(value)) {
                        return "Wrong email format";
                      }
                      if (cubit.isExistsEmail == true) {
                        return "Email already exists";
                      }
                      return null;
                    },
                    onChanged: (String _) => cubit.onFieldChange(),
                    enabled: isEnabled,
                    inputFormatters: [EmailTextInputFormatter()],
                    decoration: SharedFieldComponents.decoration(
                      context: emailFormBuilderContext,
                      isValidField: isValidField,
                      isEnabled: isEnabled,
                      labelText: labelText,
                      hintText: hintText,
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: isValidField
                            ? ColorManager.themeReverseColor(
                                context: emailFormBuilderContext,
                              )
                            : ColorManager.error(
                                context: emailFormBuilderContext,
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
