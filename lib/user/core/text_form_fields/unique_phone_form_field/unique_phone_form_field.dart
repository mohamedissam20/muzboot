import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:equatable/equatable.dart';

import '../shake.dart';
import '../shared_field_components.dart';
import '../../utils/only_english_digits_for_phone.dart';
import 'country_picker/cubit/countries.dart';
import 'country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'cubit/unique_phone_form_field_cubit.dart';
import 'cubit/unique_phone_form_field_states.dart';

class UniquePhoneFormField extends StatelessWidget {
  final UniquePhoneFormFieldCubit cubit;
  final bool isEnabled;
  final bool isPhoneMustBeUnique;
  final String? labelText;
  final String? hintText;

  const UniquePhoneFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.isPhoneMustBeUnique = true,
    this.labelText,
    this.hintText,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            UniquePhoneFormFieldCubit,
            UniquePhoneFormFieldStates,
            UniquePhoneFormFieldSelectorModel
          >(
            selector: (UniquePhoneFormFieldStates state) =>
                UniquePhoneFormFieldSelectorModel(
                  isValidField: state.isValidField,
                  countryCode: state.countryCode,
                  writtenPhoneLength: state.writtenPhoneLength,
                  countryKey: state.countryKey,
                ),
            builder:
                (
                  BuildContext phoneFormBuilderContext,
                  UniquePhoneFormFieldSelectorModel phoneBlocSelectorModel,
                ) {
                  return ShakeWidget(
                    shake: cubit.shake,
                    child: Form(
                      key: cubit.formKey,
                      child: TextFormField(
                        controller: cubit.controller,
                        focusNode: cubit.focusNode,
                        keyboardType: TextInputType.phone,
                        autovalidateMode: AutovalidateMode.disabled,
                        textAlignVertical:
                            SharedFieldComponents.textAlignVertical,
                        style: SharedFieldComponents.fieldStyle(
                          context: phoneFormBuilderContext,
                          isValidField: phoneBlocSelectorModel.isValidField,
                        ),
                        cursorColor: SharedFieldComponents.cursorColor(
                          context: phoneFormBuilderContext,
                        ),
                        cursorHeight: SharedFieldComponents.cursorHeight,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return "Phone number can't be empty";
                          }
                          if (!cubit.isValidPhoneNumber(
                            countryCode: cubit.state.countryCode,
                          )) {
                            return "Enter a valid mobile number for the selected country";
                          }
                          if (isPhoneMustBeUnique &&
                              (cubit.isExistsPhone == true ||
                                  AppConstants.existedPhones.contains(
                                    cubit.theCompletePhoneNumber,
                                  ))) {
                            return "This phone already exists";
                          }
                          return null;
                        },
                        onChanged: (String value) {
                          cubit.onChangePhone();
                        },
                        enabled: isEnabled,
                        inputFormatters: [
                          OnlyEnglishDigitsForPhone(
                            maxValue: cubit.maxInputLengthForCountry(
                              phoneBlocSelectorModel.countryCode,
                            ),
                            countryDialCode: phoneBlocSelectorModel.countryKey,
                          ),
                        ],
                        decoration: SharedFieldComponents.decoration(
                          context: phoneFormBuilderContext,
                          isValidField: phoneBlocSelectorModel.isValidField,
                          isEnabled: isEnabled,
                          labelText: labelText,
                          hintText: hintText,
                          prefixIconConstraints: BoxConstraints(
                            minHeight: AppConstants.formFieldsAndButtonsHeight,
                            maxHeight: AppConstants.formFieldsAndButtonsHeight,
                          ),
                          prefixIcon: CustomCountryPickerButton(
                            languageCode: Localizations.localeOf(
                              phoneFormBuilderContext,
                            ).languageCode,
                            initialCountryCode:
                                phoneBlocSelectorModel.countryCode,
                            onCountryChanged: (Country country) {
                              cubit.changePhoneCountry(country: country);
                            },
                          ),
                          counter: Text(
                            "${phoneBlocSelectorModel.writtenPhoneLength} digits",
                            style: SharedFieldComponents.fieldStyle(
                              context: phoneFormBuilderContext,
                              isValidField: phoneBlocSelectorModel.isValidField,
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

class UniquePhoneFormFieldSelectorModel extends Equatable {
  final bool isValidField;
  final String countryCode;
  final String writtenPhoneLength;
  final String countryKey;

  const UniquePhoneFormFieldSelectorModel({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.countryKey,
  });

  @override
  List<Object?> get props => [
    isValidField,
    countryCode,
    writtenPhoneLength,
    countryKey,
  ];
}
