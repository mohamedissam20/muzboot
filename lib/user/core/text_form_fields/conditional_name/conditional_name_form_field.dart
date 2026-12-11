import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_states.dart';
import 'package:shopping/user/core/text_form_fields/special_condition_entity.dart';

class ConditionalNameFormField extends StatelessWidget {
  final ConditionalNameFormFieldCubit cubit;
  final bool isEnabled;
  final String? fieldLabel;
  final String? hintText;
  final SpecialConditionEntity? specialCondition;

  const ConditionalNameFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.fieldLabel,
    this.hintText,
    this.specialCondition,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            ConditionalNameFormFieldCubit,
            ConditionalNameFormFieldStates,
            ConditionalNameFormFieldStates
          >(
            selector: (ConditionalNameFormFieldStates state) => state,
            builder:
                (
                  BuildContext nameFormBuilderContext,
                  ConditionalNameFormFieldStates state,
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
                          context: nameFormBuilderContext,
                          isValidField: isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: nameFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.trim().isEmpty) {
                            return "${fieldLabel ?? 'name'} can't be empty";
                          }
                          if (cubit.isExistsName == true) {
                            return "${fieldLabel ?? 'name'} already exists";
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
                        inputFormatters: [
                          // RestrictedNames(),
                        ],
                        decoration: SharedFieldComponents.decoration(
                          context: nameFormBuilderContext,
                          isValidField: isValidField,
                          isEnabled: isEnabled,
                          labelText: fieldLabel,
                          hintText: hintText,
                          prefixIcon: Icon(
                            Icons.type_specimen,
                            size: 18.r,
                            color: SharedFieldComponents.iconColor(
                              context: nameFormBuilderContext,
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
