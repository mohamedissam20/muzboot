import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/conditional_email/controller/conditional_email_form_field_states.dart';
import 'package:shopping/shared/utils/text_styles.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/color_manager.dart';
import '../../app_constants.dart';
import '../../utils/email_text_input_formatter.dart';
import '../shared_field_components.dart';

class CreateAccountEmailFormField extends StatelessWidget {
  final ConditionalEmailFormFieldCubit cubit;
  final bool isEnabled;
  final BuildContext fullFormContextForFocusNodes;
  final FocusNode? nextFocus;

  const CreateAccountEmailFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    required this.fullFormContextForFocusNodes,
    this.nextFocus,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<ConditionalEmailFormFieldCubit, ConditionalEmailFormFieldStates, bool>(
        selector: (ConditionalEmailFormFieldStates state) => state.isValidField,
        builder: (BuildContext emailFormBuilderContext, bool isValidField) {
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
                  context: emailFormBuilderContext,
                ).copyWith(
                  color: isValidField
                      ? ColorManager.themeReverseColor(
                    context: emailFormBuilderContext,
                  )
                      : ColorManager.error(
                    context: emailFormBuilderContext,
                  ),
                ),
                cursorColor: ColorManager.appMainColor(
                  context: emailFormBuilderContext,
                ),
                cursorHeight: SharedFieldComponents.cursorHeight,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (String? value) {
                  if (value == null || value.isEmpty || value.trim().isEmpty) {
                    return "Email can't be empty";
                  }
                  if (!EmailValidator.validate(value)) {
                    return "Wrong email format";
                  }
                  if (cubit.isExistsEmail == true) {
                    return "Email already exists";
                  }
                  return null;
                },
                onFieldSubmitted: (_) {
                  cubit.onFieldSubmitted(nextFocus: nextFocus, context: fullFormContextForFocusNodes);
                },
                onChanged: (String _) => cubit.onFieldChange(),
                enabled: isEnabled,
                inputFormatters: [EmailTextInputFormatter()],
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  isCollapsed: true,
                  fillColor: SharedFieldComponents.formFieldFillColor(
                    isEnabled: isEnabled,
                    context: emailFormBuilderContext,
                  ),
                  enabledBorder: SharedFieldComponents.enableBorder(
                    context: emailFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  focusedBorder: SharedFieldComponents.focusedBorder(
                    context: emailFormBuilderContext,
                    isValidField: isValidField,
                  ),
                  border: SharedFieldComponents.border(),
                  disabledBorder: SharedFieldComponents.disabledBorder(
                    context: emailFormBuilderContext,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minHeight: AppConstants.formFieldsAndButtonsHeight,
                    minWidth: 33.r,
                    maxHeight: AppConstants.formFieldsAndButtonsHeight,
                    maxWidth: 33.r,
                  ),
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: isValidField
                        ? ColorManager.themeReverseColor(
                      context: emailFormBuilderContext,
                    )
                        : ColorManager.error(context: emailFormBuilderContext),
                  ),
                  labelText: "email address",
                  labelStyle:
                  TextStyles.font14Regular(
                    context: emailFormBuilderContext,
                  ).copyWith(
                    color: isValidField
                        ? ColorManager.themeReverseColor(
                      context: emailFormBuilderContext,
                    )
                        : ColorManager.error(
                      context: emailFormBuilderContext,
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
