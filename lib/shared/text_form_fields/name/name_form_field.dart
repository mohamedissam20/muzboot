import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import '../../Themes/color_manager.dart';
import '../../Themes/text_styles.dart';
import '../../app_constants.dart';
import '../../utils/restricted_names.dart';
import '../shared_field_components.dart';
import 'cubit/name_form_field_cubit.dart';
import 'cubit/name_form_field_states.dart';

class NameFormField extends StatelessWidget {
  final NameFormFieldCubit cubit;
  final BuildContext fullPageContextForFocusNodes;
  final FocusNode? nextFocus;
  final bool isEnabled;
  final String fieldLabel;
  final EditProfileCubit? editProfileCubit;
  final String? userActualValue;

  const NameFormField({
    super.key,
    required this.cubit,
    required this.fullPageContextForFocusNodes,
    required this.nextFocus,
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
                style: TextStyles.font14Regular(context: nameFormBuilderContext)
                    .copyWith(
                      color: isValidField
                          ? ColorManager.themeReverseColor(
                              context: nameFormBuilderContext,
                            )
                          : ColorManager.error(context: nameFormBuilderContext),
                    ),
                cursorColor: ColorManager.appMainColor(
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
                onFieldSubmitted: (_) {
                  cubit.onFieldSubmitted(
                    nextFocus: nextFocus,
                    context: fullPageContextForFocusNodes,
                  );
                },
                onChanged: (String value) {
                  cubit.onFieldChange(
                    editProfileCubit: editProfileCubit,
                    userActualValue: userActualValue,
                  );
                },
                enabled: isEnabled,
                inputFormatters: [RestrictedNames()],
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  isCollapsed: true,
                  fillColor: SharedFieldComponents.formFieldFillColor(
                    isEnabled: isEnabled,
                    context: nameFormBuilderContext,
                  ),
                  enabledBorder: SharedFieldComponents.enableBorder(
                    context: nameFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  focusedBorder: SharedFieldComponents.focusedBorder(
                    context: nameFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  border: SharedFieldComponents.border(),
                  disabledBorder: SharedFieldComponents.disabledBorder(
                    context: nameFormBuilderContext,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minHeight: AppConstants.formFieldsAndButtonsHeight,
                    minWidth: 33.r,
                    maxHeight: AppConstants.formFieldsAndButtonsHeight,
                    maxWidth: 33.r,
                  ),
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
                  labelText: fieldLabel,
                  labelStyle:
                      TextStyles.font14Regular(
                        context: nameFormBuilderContext,
                      ).copyWith(
                        color: isValidField
                            ? ColorManager.themeReverseColor(
                                context: nameFormBuilderContext,
                              )
                            : ColorManager.error(
                                context: nameFormBuilderContext,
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
