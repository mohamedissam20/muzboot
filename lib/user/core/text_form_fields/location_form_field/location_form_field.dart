import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';

import 'cubit/location_form_field_cubit.dart';
import 'cubit/location_form_field_states.dart';

class LocationFormField extends StatelessWidget {
  final LocationFormFieldCubit cubit;
  final bool isEnabled;

  const LocationFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            LocationFormFieldCubit,
            LocationFormFieldStates,
            LocationFormFieldStates
          >(
            selector: (LocationFormFieldStates state) => state,
            builder:
                (
                  BuildContext locationFormBuilderContext,
                  LocationFormFieldStates state,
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
                          context: locationFormBuilderContext,
                          isValidField: isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: locationFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.trim().isEmpty) {
                            return "Location can't be empty";
                          }
                          return null;
                        },
                        onChanged: (String changedValue) =>
                            cubit.onFieldChange(),
                        enabled: isEnabled,
                        inputFormatters: const [],
                        decoration: SharedFieldComponents.decoration(
                          context: locationFormBuilderContext,
                          isValidField: isValidField,
                          isEnabled: isEnabled,
                          labelText: "location",
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            size: 18.r,
                            color: SharedFieldComponents.iconColor(
                              context: locationFormBuilderContext,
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
