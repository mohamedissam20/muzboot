import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:equatable/equatable.dart';
import '../shake.dart';
import '../shared_field_components.dart';
import '../../utils/only_english_digits_for_phone.dart';
import '../../../features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';
import '../../../features/check_phone_and_send_verification/presentation/custom_country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'cubit/phone_form_field_cubit.dart';
import 'cubit/phone_form_field_states.dart';

class PhoneFormField extends StatelessWidget {
  final PhoneFormFieldCubit cubit;
  final bool isEnabled;
  final String? labelText;
  final String? hintText;

  const PhoneFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.labelText,
    this.hintText,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocSelector<
            PhoneFormFieldCubit,
            PhoneFormFieldStates,
            PhoneBlocSelectorModel
          >(
            selector: (PhoneFormFieldStates state) => PhoneBlocSelectorModel(
              isValidField: state.isValidField,
              countryCode: state.countryCode,
              writtenPhoneLength: state.writtenPhoneLength,
              finalNumberLength: state.finalNumberLength,
              countryKey: state.countryKey,
            ),
            builder:
                (
                  BuildContext phoneFormBuilderContext,
                  PhoneBlocSelectorModel phoneBlocSelectorModel,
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
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return "Phone number can't be empty";
                          }
                          if (!cubit.isValidPhoneLength) {
                            return "Invalid phone number length";
                          }
                          if (!cubit.isValidPhoneNumber(
                            countryCode: phoneBlocSelectorModel.countryCode,
                          )) {
                            return "Invalid phone number";
                          }
                          if (cubit.isExistsPhone == true) {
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
                            maxValue:
                                cubit.countriesAndLengths[phoneBlocSelectorModel
                                        .countryCode] ==
                                    null
                                ? 10
                                : cubit
                                      .countriesAndLengths[phoneBlocSelectorModel
                                      .countryCode]![cubit
                                          .countriesAndLengths[phoneBlocSelectorModel
                                              .countryCode]!
                                          .length -
                                      1],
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
                            languageCode: 'en', // Can be dynamic if needed
                            initialCountryCode:
                                phoneBlocSelectorModel.countryCode,
                            onCountryChanged: (Country country) {
                              cubit.changePhoneCountry(country: country);
                            },
                          ),
                          counter: Text(
                            "${phoneBlocSelectorModel.writtenPhoneLength}/${phoneBlocSelectorModel.finalNumberLength} ",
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

class PhoneBlocSelectorModel extends Equatable {
  final bool isValidField;
  final String countryCode;
  final String writtenPhoneLength;
  final String finalNumberLength;
  final String countryKey;

  const PhoneBlocSelectorModel({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.finalNumberLength,
    required this.countryKey,
  });

  @override
  List<Object?> get props => [
    isValidField,
    countryCode,
    writtenPhoneLength,
    finalNumberLength,
    countryKey,
  ];
}
