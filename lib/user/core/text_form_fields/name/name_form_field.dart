import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/restricted_names.dart';
import '../shared_field_components.dart';
import 'cubit/name_form_field_cubit.dart';
import 'cubit/name_form_field_states.dart';

class NameFormField extends StatelessWidget {
  final NameFormFieldCubit cubit;
  final bool isEnabled;
  final String fieldLabel;
  final int? maxLength;

  const NameFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.fieldLabel,
    this.maxLength,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<NameFormFieldCubit, NameFormFieldStates, bool>(
        selector: (NameFormFieldStates state) => state.isValidField,
        builder: (BuildContext nameFormBuilderContext, bool isValidField) {
          final String normalizedLabel = fieldLabel.toLowerCase().replaceAll(
            RegExp(r'[^a-z]'),
            '',
          );
          return ShakeWidget(
            shake: cubit.shake,
            child: Form(
              key: cubit.formKey,
              child: TextFormField(
                controller: cubit.controller,
                focusNode: cubit.focusNode,
                textAlignVertical: SharedFieldComponents.textAlignVertical,
                style: SharedFieldComponents.fieldStyle(
                  context: nameFormBuilderContext,
                  isValidField: isValidField,
                ),
                cursorColor: SharedFieldComponents.cursorColor(
                  context: nameFormBuilderContext,
                ),
                cursorHeight: SharedFieldComponents.cursorHeight,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: maxLength,
                validator: (String? value) {
                  if (value == null || value.isEmpty || value.trim().isEmpty) {
                    return "$fieldLabel can't be empty";
                  }
                  if (maxLength != null && value.trim().length > maxLength!) {
                    return '$fieldLabel must contain $maxLength characters or fewer';
                  }
                  return null;
                },
                onChanged: (String value) {
                  cubit.onFieldChange();
                },
                enabled: isEnabled,
                inputFormatters: [RestrictedNames()],
                decoration: SharedFieldComponents.decoration(
                  context: nameFormBuilderContext,
                  isValidField: isValidField,
                  isEnabled: isEnabled,
                  labelText: fieldLabel,
                  prefixIcon: Icon(
                    normalizedLabel == 'firstname'
                        ? Icons.person
                        : normalizedLabel == 'fullname'
                        ? Icons.person_outline_rounded
                        : normalizedLabel == 'lastname'
                        ? Icons.family_restroom
                        : Icons.type_specimen,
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
