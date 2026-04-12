import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field/cubit/phone_form_field_states.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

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
    phoneListener();
  }

  void phoneListener() {
    if (!AppConstants.verifiedPhones.contains(phoneFormFieldCubit.theCompletePhoneNumber)) {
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
