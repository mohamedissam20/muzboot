import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import '../../Themes/color_manager.dart';
import '../../app_constants.dart';
import '../../text_input_formatters/only_english_digits_for_phone.dart';
import '../shake.dart';
import '../shared_field_components.dart';
import 'cubit/phone_form_field_cubit.dart';
import 'cubit/phone_form_field_states.dart';

class PhoneFormField extends StatelessWidget {
  final PhoneFormFieldCubit cubit;
  final bool isEnabled;
  final EditProfileCubit? editProfileCubit;
  final List<String>? verifiedPhones;
  final String? labelText;

  const PhoneFormField({
    super.key,
    required this.cubit,
    required this.isEnabled,
    this.editProfileCubit,
    this.verifiedPhones,
    this.labelText,
  });

  @override
  Widget build(BuildContext _) {
    return BlocProvider.value(
      value: cubit,
      child: BlocSelector<PhoneFormFieldCubit, PhoneFormFieldStates, PhoneBlocSelectorModel>(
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
                  child: IntlPhoneField(
                    disableLengthCheck: true,
                    controller: cubit.controller,
                    focusNode: cubit.focusNode,
                    dropdownTextStyle:
                        TextStyles.font14Regular(
                          context: phoneFormBuilderContext,
                        ).copyWith(
                          color: phoneBlocSelectorModel.isValidField
                              ? ColorManager.themeReverseColor(
                                  context: phoneFormBuilderContext,
                                )
                              : ColorManager.error(
                                  context: phoneFormBuilderContext,
                                ),
                        ),
                    keyboardType: TextInputType.phone,
                    initialCountryCode: phoneBlocSelectorModel.countryCode,
                    autovalidateMode: AutovalidateMode.disabled,
                    textAlignVertical: SharedFieldComponents.textAlignVertical,
                    style:
                        TextStyles.font14Regular(
                          context: phoneFormBuilderContext,
                        ).copyWith(
                          color: phoneBlocSelectorModel.isValidField
                              ? ColorManager.themeReverseColor(
                                  context: phoneFormBuilderContext,
                                )
                              : ColorManager.error(
                                  context: phoneFormBuilderContext,
                                ),
                        ),
                    cursorColor: ColorManager.appMainColor(
                      context: phoneFormBuilderContext,
                    ),
                    cursorHeight: SharedFieldComponents.cursorHeight,
                    textInputAction: TextInputAction.next,
                    validator: (PhoneNumber? value) {
                      if (value == null) {
                        return "Email can't be empty";
                      }
                      if (!cubit.isValidPhoneLength) {
                        return "Invalid phone number length";
                      }
                      if (!cubit.isValidPhoneNumber(
                        countryCode: cubit.state.countryCode,
                      )) {
                        return "Invalid phone number";
                      }
                      if (cubit.isExistsPhone == true) {
                        return "This phone is already exists";
                      }
                      return null;
                    },
                    onSubmitted: (_) {
                      FocusScope.of(phoneFormBuilderContext).unfocus();
                      // cubit.onFieldSubmitted(nextFocus: nextFocus, context: fullPageContextForFocusNodes);
                    },
                    onChanged: (PhoneNumber value) {
                      cubit.onChangePhone(
                        editProfileCubit: editProfileCubit,
                        verifiedPhones: verifiedPhones,
                      );
                    },
                    onCountryChanged: (Country country) {
                      cubit.changePhoneCountry(
                        country: country,
                        editProfileCubit: editProfileCubit,
                        verifiedPhones: verifiedPhones,
                      );
                    },
                    enabled: isEnabled,
                    inputFormatters: [
                      OnlyEnglishDigitsForPhone(
                        maxValue:
                            cubit.countriesAndLengths[phoneBlocSelectorModel
                                    .countryCode] ==
                                null
                            ? 10
                            : cubit.countriesAndLengths[phoneBlocSelectorModel
                                  .countryCode]![cubit
                                      .countriesAndLengths[phoneBlocSelectorModel
                                          .countryCode]!
                                      .length -
                                  1],
                      ),
                    ],
                    showCountryFlag: false,
                    dropdownIcon: Icon(
                      Icons.arrow_drop_down,
                      color: phoneBlocSelectorModel.isValidField
                          ? Theme.of(
                              phoneFormBuilderContext,
                            ).textTheme.bodyMedium!.color
                          : ColorManager.error(
                              context: phoneFormBuilderContext,
                            ),
                      size: 0,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      isCollapsed: true,
                      fillColor: SharedFieldComponents.formFieldFillColor(
                        isEnabled: isEnabled,
                        context: phoneFormBuilderContext,
                      ),
                      enabledBorder: SharedFieldComponents.enableBorder(
                        context: phoneFormBuilderContext,
                        isValidField: phoneBlocSelectorModel.isValidField,
                      ),
                      focusedBorder: SharedFieldComponents.focusedBorder(
                        context: phoneFormBuilderContext,
                        isValidField: phoneBlocSelectorModel.isValidField,
                      ),
                      border: SharedFieldComponents.border(),
                      disabledBorder: SharedFieldComponents.disabledBorder(
                        context: phoneFormBuilderContext,
                      ),
                      prefixIconConstraints: BoxConstraints(
                        minHeight: AppConstants.formFieldsAndButtonsHeight,
                        maxHeight: AppConstants.formFieldsAndButtonsHeight,
                      ),
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        color: phoneBlocSelectorModel.isValidField
                            ? Theme.of(
                                phoneFormBuilderContext,
                              ).textTheme.bodyMedium!.color
                            : ColorManager.error(
                                context: phoneFormBuilderContext,
                              ),
                      ),
                      labelText: labelText ?? "whatsapp",
                      labelStyle:
                          TextStyles.font14Regular(
                            context: phoneFormBuilderContext,
                          ).copyWith(
                            color: phoneBlocSelectorModel.isValidField
                                ? ColorManager.themeReverseColor(
                                    context: phoneFormBuilderContext,
                                  )
                                : ColorManager.error(
                                    context: phoneFormBuilderContext,
                                  ),
                          ),
                      suffixText:
                          "${phoneBlocSelectorModel.writtenPhoneLength}/${phoneBlocSelectorModel.finalNumberLength}  ",
                      suffixStyle:
                          TextStyles.font14Regular(
                            context: phoneFormBuilderContext,
                          ).copyWith(
                            color: phoneBlocSelectorModel.isValidField
                                ? ColorManager.themeReverseColor(
                                    context: phoneFormBuilderContext,
                                  )
                                : ColorManager.error(
                                    context: phoneFormBuilderContext,
                                  ),
                          ),
                      counterText: "",
                      counterStyle: Theme.of(
                        phoneFormBuilderContext,
                      ).textTheme.bodyMedium!.copyWith(fontSize: 0),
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
