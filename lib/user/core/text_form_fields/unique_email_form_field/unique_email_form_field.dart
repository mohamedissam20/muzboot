import 'package:email_validator/email_validator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/email_text_input_formatter.dart';

import 'controller/unique_email_form_field_cubit.dart';
import 'controller/unique_email_form_field_states.dart';

class UniqueEmailFormField extends StatelessWidget {
  final UniqueEmailFormFieldCubit cubit;
  final bool isEnabled;
  final String? hintText;
  final String? labelText;

  // false => reject already-existing email (sign up flow)
  // true  => require existing email (forget password flow)
  final bool isEmailMustBeExists;

  const UniqueEmailFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.hintText,
    this.labelText,
    required this.isEmailMustBeExists,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            UniqueEmailFormFieldCubit,
            UniqueEmailFormFieldStates,
            bool
          >(
            selector: (UniqueEmailFormFieldStates state) =>
                state.isValidField,
            builder: (BuildContext emailFormBuilderContext, bool isValidField) {
              return ShakeWidget(
                shake: cubit.shake,
                child: Form(
                  key: cubit.formKey,
                  child: TextFormField(
                    controller: cubit.controller,
                    focusNode: cubit.focusNode,
                    textAlignVertical: SharedFieldComponents.textAlignVertical,
                    style: SharedFieldComponents.fieldStyle(
                      context: emailFormBuilderContext,
                      isValidField: isValidField,
                    ),
                    cursorColor: SharedFieldComponents.cursorColor(
                      context: emailFormBuilderContext,
                    ),
                    cursorHeight: SharedFieldComponents.cursorHeight,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    validator: (String? value) {
                      if (value == null ||
                          value.isEmpty ||
                          value.trim().isEmpty) {
                        return "Email can't be empty";
                      }
                      if (!EmailValidator.validate(value)) {
                        return "Wrong email format";
                      }

                      if (isEmailMustBeExists) {
                        if (cubit.isExistsEmail == false) {
                          return "This email is not exists";
                        }
                      } else {
                        if (cubit.isExistsEmail == true || AppConstants.existedEmails.contains(value.trim())) {
                          return "Email already exists";
                        }
                      }

                      return null;
                    },
                    onChanged: (String _) {
                      cubit.isExistsEmail = isEmailMustBeExists;
                      cubit.onFieldChange();
                    },
                    enabled: isEnabled,
                    inputFormatters: [EmailTextInputFormatter()],
                    decoration: SharedFieldComponents.decoration(
                      context: emailFormBuilderContext,
                      isValidField: isValidField,
                      isEnabled: isEnabled,
                      labelText: labelText ?? "email address",
                      hintText: hintText,
                      prefixIcon: Icon(
                        Icons.email_outlined,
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
