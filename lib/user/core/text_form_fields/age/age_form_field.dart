import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../shake.dart';
import '../shared_field_components.dart';
import 'cubit/age_form_field_cubit.dart';
import 'cubit/age_form_field_states.dart';

class AgeFormField extends StatelessWidget {
  final AgeFormFieldCubit cubit;
  final bool isEnabled;
  final FocusNode? nextFocusNode;
  final TextInputAction textInputAction;

  const AgeFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.nextFocusNode,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            AgeFormFieldCubit,
            AgeFormFieldStates,
            AgeFormFieldStates
          >(
            selector: (AgeFormFieldStates state) => state,
            builder:
                (BuildContext ageFormBuilderContext, AgeFormFieldStates state) {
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
                          context: ageFormBuilderContext,
                          isValidField: state.isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: ageFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        keyboardType: TextInputType.number,
                        textInputAction: textInputAction,
                        onFieldSubmitted: (String value) {
                          nextFocusNode?.requestFocus();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Age can't be empty";
                          }

                          final int? age = int.tryParse(value.trim());
                          if (age == null || age < 1 || age > 120) {
                            return 'Enter an age between 1 and 120.';
                          }

                          return null;
                        },
                        onChanged: (String value) => cubit.onFieldChange(),
                        enabled: isEnabled,
                        decoration: SharedFieldComponents.decoration(
                          context: ageFormBuilderContext,
                          isValidField: state.isValidField,
                          isEnabled: isEnabled,
                          labelText: 'Age',
                          prefixIcon: Icon(
                            Icons.cake_outlined,
                            size: 18.r,
                            color: SharedFieldComponents.iconColor(
                              context: ageFormBuilderContext,
                              isValidField: state.isValidField,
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
