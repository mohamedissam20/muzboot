import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Themes/color_manager.dart';
import '../../Themes/text_styles.dart';
import '../../app_constants.dart';
import '../shared_field_components.dart';
import 'cubit/location_form_field_cubit.dart';
import 'cubit/location_form_field_states.dart';


class LocationFormField extends StatelessWidget {
  final LocationFormFieldCubit cubit;
  final BuildContext fullPageContextForFocusNodes;
  final FocusNode? nextFocus;
  final bool isEnabled;

  const LocationFormField({super.key, required this.cubit, required this.fullPageContextForFocusNodes, required this.nextFocus, required this.isEnabled});

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<LocationFormFieldCubit,LocationFormFieldStates,bool>(
        selector: (LocationFormFieldStates state)=> state.isValidField,
        builder: (BuildContext locationFormBuilderContext,bool isValidField){
          return ShakeWidget(
            shake: cubit.shake,
            child: Form(
              key: cubit.formKey,
              child: TextFormField(
                controller: cubit.controller,
                focusNode: cubit.focusNode,
                textAlignVertical : SharedFieldComponents.textAlignVertical,
                style: TextStyles.font14Regular(context: locationFormBuilderContext).copyWith(color: isValidField ? ColorManager.themeReverseColor(context: locationFormBuilderContext) : ColorManager.error(context: locationFormBuilderContext),),
                cursorColor: ColorManager.appMainColor(context: locationFormBuilderContext),
                cursorHeight : SharedFieldComponents.cursorHeight,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                validator: (String? value){
                  if(value == null || value.isEmpty || value.trim().isEmpty)
                  {
                    return "Location can't be empty";
                  }
                  return null;
                },
                onFieldSubmitted: (_){
                  cubit.onFieldSubmitted(nextFocus: nextFocus, context: fullPageContextForFocusNodes);
                },
                onChanged: (String _ )=> cubit.onFieldChange(),
                enabled: isEnabled,
                inputFormatters: [],
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  isCollapsed: true,
                  fillColor: SharedFieldComponents.formFieldFillColor(isEnabled: isEnabled, context: locationFormBuilderContext),
                  enabledBorder: SharedFieldComponents.enableBorder(context: locationFormBuilderContext, isValidField: isValidField),
                  focusedBorder: SharedFieldComponents.focusedBorder(context: locationFormBuilderContext, isValidField: isValidField),
                  border: SharedFieldComponents.border(),
                  disabledBorder: SharedFieldComponents.disabledBorder(context: locationFormBuilderContext),
                  prefixIconConstraints: BoxConstraints(
                    minHeight: AppConstants.formFieldsAndButtonsHeight,
                    minWidth: 33.r,
                    maxHeight: AppConstants.formFieldsAndButtonsHeight,
                    maxWidth: 33.r,
                  ),
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: isValidField ? ColorManager.themeReverseColor(context: locationFormBuilderContext) : ColorManager.error(context: locationFormBuilderContext),
                  ),
                  labelText: "location",
                  labelStyle: TextStyles.font14Regular(context: locationFormBuilderContext).copyWith(color: isValidField ? ColorManager.themeReverseColor(context: locationFormBuilderContext) : ColorManager.error(context: locationFormBuilderContext),),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}