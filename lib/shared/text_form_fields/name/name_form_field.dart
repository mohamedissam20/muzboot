import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import '../../utils/color_manager.dart';
import '../../utils/restricted_names.dart';
import '../shared_field_components.dart';
import 'cubit/name_form_field_cubit.dart';
import 'cubit/name_form_field_states.dart';

class NameFormField extends StatelessWidget {
  final NameFormFieldCubit cubit;
  final bool isEnabled;
  final String fieldLabel;
  final EditProfileCubit? editProfileCubit;
  final String? userActualValue;

  const NameFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.fieldLabel,
    this.editProfileCubit,
    this.userActualValue,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<NameFormFieldCubit, NameFormFieldStates, bool>(
        selector: (NameFormFieldStates state) => state.isValidField,
        builder: (BuildContext nameFormBuilderContext, bool isValidField) {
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
                textInputAction: TextInputAction.next,
                validator: (String? value) {
                  if (value == null || value.isEmpty || value.trim().isEmpty) {
                    return "$fieldLabel can't be empty";
                  }
                  return null;
                },
                onChanged: (String value) {
                  cubit.onFieldChange(
                    editProfileCubit: editProfileCubit,
                    userActualValue: userActualValue,
                  );
                },
                enabled: isEnabled,
                inputFormatters: [RestrictedNames()],
                decoration: SharedFieldComponents.decoration(
                  context: nameFormBuilderContext,
                  isValidField: isValidField,
                  isEnabled: isEnabled,
                  labelText: fieldLabel,
                  prefixIcon: Icon(
                    fieldLabel == "firstname"
                        ? Icons.person
                        : fieldLabel == "lastname"
                        ? Icons.family_restroom
                        : Icons.type_specimen,
                    color: isValidField
                        ? ColorManager.themeReverseColor(
                            context: nameFormBuilderContext,
                          )
                        : ColorManager.error(context: nameFormBuilderContext),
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
