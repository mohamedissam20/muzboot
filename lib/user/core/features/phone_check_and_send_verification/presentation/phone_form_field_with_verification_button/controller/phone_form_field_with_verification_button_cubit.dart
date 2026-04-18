import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'package:shopping/user/core/utils/is_valid_phone.dart';

import '../../../../../text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import '../../../../../text_form_fields/phone_form_field/cubit/phone_form_field_states.dart';

class PhoneFormFieldWithVerificationButtonCubit
    extends Cubit<PhoneFormFieldWithVerificationButtonStates> {
  final PhoneFormFieldCubit phoneFormFieldCubit;
  PhoneFormFieldWithVerificationButtonCubit({required this.phoneFormFieldCubit})
    : super(PhoneFormFieldWithVerificationButtonStates.initial()) {
    phoneFormFieldCubit.stream.listen(phoneStateListener);
    phoneFormFieldCubit.controller.addListener(phoneControllerListener);
  }

  @override
  Future<void> close() {
    phoneFormFieldCubit.close();
    return super.close();
  }

  void phoneStateListener(PhoneFormFieldStates phoneState) {
    phoneListener();
  }

  void phoneControllerListener() {
    phoneFormFieldCubit.isExistsPhone = false;
    phoneFormFieldCubit.isValidPhoneLength = isValidPhone(
      value: phoneFormFieldCubit.controller.text.trim(),
      iSOneLength:
          phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                  .state
                  .countryCode] ==
              null
          ? true
          : phoneFormFieldCubit
                    .countriesAndLengths[phoneFormFieldCubit.state.countryCode]!
                    .length ==
                1
          ? true
          : false,
      theLength:
          phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                  .state
                  .countryCode] ==
              null
          ? 10
          : phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                .state
                .countryCode]![phoneFormFieldCubit
                    .countriesAndLengths[phoneFormFieldCubit.state.countryCode]!
                    .length -
                1],
      minLength:
          phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                  .state
                  .countryCode] ==
              null
          ? 10
          : phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                .state
                .countryCode]![0],
      maxLength:
          phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                  .state
                  .countryCode] ==
              null
          ? 10
          : phoneFormFieldCubit.countriesAndLengths[phoneFormFieldCubit
                .state
                .countryCode]![phoneFormFieldCubit
                    .countriesAndLengths[phoneFormFieldCubit.state.countryCode]!
                    .length -
                1],
    );
    phoneFormFieldCubit.theCompletePhoneNumber =
        phoneFormFieldCubit.state.countryCode == 'EG'
        ? "${phoneFormFieldCubit.state.countryKey}${phoneFormFieldCubit.controller.text}"
              .replaceFirst("0", "")
        : "${phoneFormFieldCubit.state.countryKey}${phoneFormFieldCubit.controller.text}";

    phoneListener();
  }

  void phoneListener() {
    if (!AppConstants.verifiedPhones.contains(
      phoneFormFieldCubit.theCompletePhoneNumber,
    )) {
      emit(
        state.copyWith(
          phoneVerificationStatus: PhoneVerificationStatus.notVerified,
          disablePhoneVerificationButton:
              !phoneFormFieldCubit.isValidPhoneLength,
        ),
      );
    } else {
      emit(
        state.copyWith(
          disablePhoneVerificationButton: true,
          phoneVerificationStatus: PhoneVerificationStatus.verified,
        ),
      );
    }
  }

  Future<void> verifyPhone() async {
    if (!await phoneFormFieldCubit.isPhoneExists(
      startLoading: () => emit(
        state.copyWith(
          phoneVerificationStatus: PhoneVerificationStatus.verifying,
        ),
      ),
    )) {
      emit(
        state.copyWith(
          phoneVerificationStatus: PhoneVerificationStatus.notVerified,
        ),
      );
    } else {
      emit(VerifyPhoneState(previousState: state));
    }
  }

  void backFromVerifyingPageWithoutVerifying() => emit(
    state.copyWith(
      phoneVerificationStatus: PhoneVerificationStatus.notVerified,
    ),
  );

  void successVerifyPhone() {
    AppConstants.verifiedPhones.add(phoneFormFieldCubit.theCompletePhoneNumber);
    emit(
      state.copyWith(
        disablePhoneVerificationButton: true,
        phoneVerificationStatus: PhoneVerificationStatus.verified,
      ),
    );
  }
}
