import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
  Widget build(BuildContext context) {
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
                  finalNumberLength: state.finalNumberLength,
                  countryKey: state.countryKey,
                  shakeRevision: state.shakeRevision,
                ),
            builder:
                (
                  BuildContext phoneFormBuilderContext,
                  UniquePhoneFormFieldSelectorModel phoneBlocSelectorModel,
                ) {
                  return ShakeWidget(
                    shakeRevision: phoneBlocSelectorModel.shakeRevision,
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
                          labelText: labelText ?? 'Phone number',
                          hintText: hintText,
                          prefixIconConstraints: BoxConstraints(
                            minHeight: 48.h,
                            maxHeight: 48.h,
                          ),
                          prefixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomCountryPickerButton(
                                languageCode: Localizations.localeOf(
                                  phoneFormBuilderContext,
                                ).languageCode,
                                initialCountryCode:
                                    phoneBlocSelectorModel.countryCode,
                                onCountryChanged: (Country country) {
                                  cubit.changePhoneCountry(country: country);
                                },
                              ),
                              Container(
                                width: 1,
                                height: 20.h,
                                color: Theme.of(phoneFormBuilderContext)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                              SizedBox(width: 8.w),
                            ],
                          ),
                          suffix: Tooltip(
                            message:
                                '${phoneBlocSelectorModel.writtenPhoneLength} digits entered; accepted length ${phoneBlocSelectorModel.finalNumberLength}',
                            child: Semantics(
                              label:
                                  '${phoneBlocSelectorModel.writtenPhoneLength} digits entered, accepted length ${phoneBlocSelectorModel.finalNumberLength}',
                              child: Container(
                                margin: EdgeInsetsDirectional.only(start: 6.w),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(phoneFormBuilderContext)
                                      .colorScheme
                                      .surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: Theme.of(phoneFormBuilderContext)
                                        .colorScheme
                                        .outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  '${phoneBlocSelectorModel.writtenPhoneLength}/${phoneBlocSelectorModel.finalNumberLength.replaceAll(" - ", "–")}',
                                  style: Theme.of(phoneFormBuilderContext)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: Theme.of(phoneFormBuilderContext)
                                            .colorScheme
                                            .onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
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
  final String finalNumberLength;
  final String countryKey;
  final int shakeRevision;

  const UniquePhoneFormFieldSelectorModel({
    required this.isValidField,
    required this.countryCode,
    required this.writtenPhoneLength,
    required this.finalNumberLength,
    required this.countryKey,
    required this.shakeRevision,
  });

  @override
  List<Object?> get props => [
    isValidField,
    countryCode,
    writtenPhoneLength,
    finalNumberLength,
    countryKey,
    shakeRevision,
  ];
}
