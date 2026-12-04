import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/countries.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/helpers.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class PhoneAccessForm extends StatelessWidget {
  final bool isSupabaseConfigured;

  const PhoneAccessForm({super.key, required this.isSupabaseConfigured});

  @override
  Widget build(BuildContext context) {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    return BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
      selector: (AccountAccessState state) => state.isBusy,
      builder: (BuildContext context, bool isBusy) => Column(
        key: const ValueKey<String>('phone-access-form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: isBusy ? null : () => cubit.setPhoneMode(value: false),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Use email instead'),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Continue with your phone',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6.h),
          Text(
            'Enter a mobile number where you can receive a one-time code.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          SizedBox(height: 20.h),
          BlocSelector<AccountAccessCubit, AccountAccessState, String>(
            selector: (AccountAccessState state) => state.selectedCountryKey,
            builder: (BuildContext context, String countryKey) {
              return BlocSelector<
                AccountAccessCubit,
                AccountAccessState,
                String?
              >(
                selector: (AccountAccessState state) => state.phoneError,
                builder: (BuildContext context, String? phoneError) {
                  return TextFormField(
                    controller: cubit.phoneController,
                    enabled: !isBusy,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[
                      AutofillHints.telephoneNumber,
                    ],
                    onChanged: (String value) =>
                        cubit.markPhoneEdited(phone: value),
                    onFieldSubmitted: (String submittedValue) {
                      cubit.phoneController.text = submittedValue;
                      cubit.requestPhoneOtpFromPhoneField();
                    },
                    style: SharedFieldComponents.fieldStyle(
                      context: context,
                      isValidField: phoneError == null,
                    ),
                    cursorColor: SharedFieldComponents.cursorColor(
                      context: context,
                    ),
                    cursorHeight: SharedFieldComponents.cursorHeight,
                    decoration: SharedFieldComponents.decoration(
                      context: context,
                      isValidField: phoneError == null,
                      isEnabled: !isBusy,
                      labelText: 'Phone number',
                      hintText: 'Enter your mobile number',
                      prefixIcon: CustomCountryPickerButton(
                        initialCountryCode: countryKey,
                        onCountryChanged: (Country country) {
                          cubit.setPhoneCountry(
                            countryKey: country.code,
                            countryCallingCode: country.phoneCallingCode,
                          );
                        },
                      ),
                      prefixIconConstraints: BoxConstraints(
                        minHeight: 48.h,
                        minWidth: 102.w,
                      ),
                    ).copyWith(errorText: phoneError),
                  );
                },
              );
            },
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: colors.onTertiaryContainer,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'You need access to this number each time you sign in. If you lose it and have no recovery option, you may lose access to the account. A number reassigned by a carrier could receive its verification codes.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onTertiaryContainer),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          SharedButton(
            text: 'Send verification code',
            icon: Icons.sms_outlined,
            isLoading: isBusy,
            func: isBusy || !isSupabaseConfigured
                ? null
                : cubit.requestPhoneOtpFromPhoneField,
          ),
        ],
      ),
    );
  }
}
