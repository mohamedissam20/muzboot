import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/text_form_fields/shared_field_components.dart';
import '../../Themes/color_manager.dart';
import '../../Themes/text_styles.dart';
import '../../app_constants.dart';
import 'cubit/password_form_field_cubit.dart';
import 'cubit/password_form_field_states.dart';


class PasswordFormField extends StatelessWidget {
  final PasswordFormFieldCubit cubit;
  final BuildContext fullPageContextForFocusNodes;
  final FocusNode? nextFocus;
  final bool isEnabled;
  final bool isConfirmPassword;

  const PasswordFormField({super.key, required this.cubit, required this.fullPageContextForFocusNodes, required this.nextFocus, required this.isEnabled,required this.isConfirmPassword});

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<PasswordFormFieldCubit,PasswordFormFieldStates,bool>(
        selector: (PasswordFormFieldStates state)=> state.isValidField,
        builder: (BuildContext _,bool isValidField){
          return ShakeWidget(
            shake: cubit.shake,
            child: Form(
              key: cubit.formKey,
              child: BlocSelector<PasswordFormFieldCubit,PasswordFormFieldStates,bool>(
                selector: (PasswordFormFieldStates state)=> state.isVisiblePassword,
                builder: (BuildContext visibilityIconBuilderContext,bool isVisiblePassword)=> TextFormField(
                  controller: cubit.controller,
                  focusNode: cubit.focusNode,
                  textAlignVertical : SharedFieldComponents.textAlignVertical,
                  style: TextStyles.font14Regular(context: visibilityIconBuilderContext).copyWith(color: isValidField ? ColorManager.themeReverseColor(context: visibilityIconBuilderContext) : ColorManager.error(context: visibilityIconBuilderContext),),
                  cursorColor: ColorManager.appMainColor(context: visibilityIconBuilderContext),
                  cursorHeight : SharedFieldComponents.cursorHeight,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: !isVisiblePassword,
                  textInputAction: TextInputAction.next,
                  validator: (String? value){
                    if(value == null || value.isEmpty || value.trim().isEmpty)
                    {
                      return "Password can't be empty";
                    }
                    if(value.length < 6)
                    {
                      return "Password length can't be < 6";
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
                    fillColor: SharedFieldComponents.formFieldFillColor(isEnabled: isEnabled, context: visibilityIconBuilderContext),
                    enabledBorder: SharedFieldComponents.enableBorder(context: visibilityIconBuilderContext, isValidField: isValidField),
                    focusedBorder: SharedFieldComponents.focusedBorder(context: visibilityIconBuilderContext, isValidField: isValidField),
                    border: SharedFieldComponents.border(),
                    disabledBorder: SharedFieldComponents.disabledBorder(context: visibilityIconBuilderContext),
                    prefixIconConstraints: BoxConstraints(
                      minHeight: AppConstants.formFieldsAndButtonsHeight,
                      minWidth: 33.r,
                      maxHeight: AppConstants.formFieldsAndButtonsHeight,
                      maxWidth: 33.r,
                    ),
                    suffixIconConstraints: BoxConstraints(
                      minHeight: AppConstants.formFieldsAndButtonsHeight,
                      minWidth: 33.r,
                      maxHeight: AppConstants.formFieldsAndButtonsHeight,
                      maxWidth: 33.r,
                    ),
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: isValidField ? ColorManager.themeReverseColor(context: visibilityIconBuilderContext) : ColorManager.error(context: visibilityIconBuilderContext),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: (){
                        cubit.passwordVisibilityToggle();
                      },
                      child: Icon(
                        isVisiblePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: isValidField ? ColorManager.themeReverseColor(context: visibilityIconBuilderContext) : ColorManager.error(context: visibilityIconBuilderContext),
                      ),
                    ),
                    labelText: isConfirmPassword ? "confirm password" : "password",
                    labelStyle: TextStyles.font14Regular(context: visibilityIconBuilderContext).copyWith(color: isValidField ? ColorManager.themeReverseColor(context: visibilityIconBuilderContext) : ColorManager.error(context: visibilityIconBuilderContext),),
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