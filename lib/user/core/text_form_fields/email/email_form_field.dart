import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:email_validator/email_validator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/special_condition_entity.dart';

import '../../utils/email_text_input_formatter.dart';
import '../shared_field_components.dart';
import 'cubit/email_form_field_cubit.dart';
import 'cubit/email_form_field_states.dart';

class EmailFormField extends StatelessWidget {
  final EmailFormFieldCubit cubit;
  final bool isEnabled;
  final SpecialConditionEntity? specialCondition;
  final String? labelText;
  final String? hintText;
  final FocusNode? nextFocusNode;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  const EmailFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.specialCondition,
    this.labelText,
    this.hintText,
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
            EmailFormFieldCubit,
            EmailFormFieldStates,
            EmailFormFieldStates
          >(
            selector: (EmailFormFieldStates state) => state,
            builder:
                (
                  BuildContext emailFormBuilderContext,
                  EmailFormFieldStates state,
                ) {
                  final bool isValidField = state.isValidField;
                  return ShakeWidget(
                    shakeRevision: state.shakeRevision,
                    child: Form(
                      key: cubit.formKey,
                      child: TextFormField(
                        controller: cubit.controller,
                        focusNode: cubit.focusNode,
                        textAlignVertical:
                            SharedFieldComponents.textAlignVertical,
                        style: SharedFieldComponents.fieldStyle(
                          context: emailFormBuilderContext,
                          isValidField: isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: emailFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: textInputAction,
                        onFieldSubmitted: (String value) {
                          nextFocusNode?.requestFocus();
                          onSubmitted?.call();
                        },
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.trim().isEmpty) {
                            return "Email can't be empty";
                          }
                          if (!EmailValidator.validate(value.trim())) {
                            return "Wrong email format";
                          }
                          if (specialCondition != null &&
                              specialCondition!.condition) {
                            return specialCondition!.message;
                          }
                          return null;
                        },
                        onChanged: (String changedValue) =>
                            cubit.onFieldChange(),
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
                            size: 18.r,
                            color: SharedFieldComponents.iconColor(
                              context: emailFormBuilderContext,
                              isValidField: isValidField,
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
