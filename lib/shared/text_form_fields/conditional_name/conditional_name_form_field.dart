import 'package:shopping/shared/utils/text_styles.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_states.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/text_form_fields/special_condition_entity.dart';
import '../../utils/color_manager.dart';
import '../../app_constants.dart';
import '../../utils/restricted_names.dart';
import '../shared_field_components.dart';

class ConditionalNameFormField extends StatelessWidget {
  final ConditionalNameFormFieldCubit cubit;
  final bool isEnabled;
  final String fieldLabel;
  final SpecialConditionEntity? specialCondition;
  final BuildContext fullFormContextForFocusNodes;
  final FocusNode? nextFocus;

  const ConditionalNameFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.fieldLabel,
    this.specialCondition,
    required this.fullFormContextForFocusNodes,
    this.nextFocus,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            ConditionalNameFormFieldCubit,
            ConditionalNameFormFieldStates,
            bool
          >(
            selector: (ConditionalNameFormFieldStates state) =>
                state.isValidField,
            builder: (BuildContext nameFormBuilderContext, bool isValidField) {
              return ShakeWidget(
                shake: cubit.shake,
                child: Form(
                  key: cubit.formKey,
                  child: TextFormField(
                    controller: cubit.controller,
                    focusNode: cubit.focusNode,
                    textAlignVertical: SharedFieldComponents.textAlignVertical,
                    style:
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
                    cursorColor: ColorManager.appMainColor(
                      context: nameFormBuilderContext,
                    ),
                    cursorHeight: SharedFieldComponents.cursorHeight,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: (String? value) {
                      if (value == null ||
                          value.isEmpty ||
                          value.trim().isEmpty) {
                        return "$fieldLabel can't be empty";
                      }
                      if (cubit.isExistsName == true) {
                        return "$fieldLabel already exists";
                      }
                      if (specialCondition != null &&
                          specialCondition!.condition) {
                        return specialCondition!.message;
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) {
                      cubit.onFieldSubmitted(nextFocus: nextFocus, context: fullFormContextForFocusNodes);
                    },
                    onChanged: (String _) => cubit.onFieldChange(),
                    enabled: isEnabled,
                    inputFormatters: [
                      // RestrictedNames(),
                    ],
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
                        Icons.type_specimen,
                        color: isValidField
                            ? ColorManager.themeReverseColor(
                                context: nameFormBuilderContext,
                              )
                            : ColorManager.error(
                                context: nameFormBuilderContext,
                              ),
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
