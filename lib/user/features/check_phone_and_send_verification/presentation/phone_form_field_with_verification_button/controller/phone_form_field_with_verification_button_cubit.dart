import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

import '../../../../../core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'handlers/phone_form_field_with_verification_button_handler.dart';

class PhoneFormFieldWithVerificationButtonCubit
    extends Cubit<PhoneFormFieldWithVerificationButtonStates> {
  final PhoneFormFieldCubit phoneFormFieldCubit;

  late final PhoneFormFieldWithVerificationButtonHandler
  phoneFormFieldWithVerificationButtonHandler;

  PhoneFormFieldWithVerificationButtonCubit({required this.phoneFormFieldCubit})
    : super(PhoneFormFieldWithVerificationButtonStates.initial()) {
    phoneFormFieldWithVerificationButtonHandler =
        PhoneFormFieldWithVerificationButtonHandler(this);
    phoneFormFieldWithVerificationButtonHandler.subscribe();
  }

  void updatePhoneState({
    required PhoneVerificationStatus phoneVerificationStatus,
    bool? disablePhoneVerificationButton,
  }) {
    emit(
      state.copyWith(
        phoneVerificationStatus: phoneVerificationStatus,
        disablePhoneVerificationButton:
            disablePhoneVerificationButton ??
            state.disablePhoneVerificationButton,
      ),
    );
  }

  void setVerifyingState() {
    emit(
      state.copyWith(
        phoneVerificationStatus: PhoneVerificationStatus.verifying,
      ),
    );
  }

  void notifyVerifyPhoneState() {
    emit(VerifyPhoneState(previousState: state));
  }

  @override
  Future<void> close() async {
    await phoneFormFieldWithVerificationButtonHandler.dispose();
    await phoneFormFieldCubit.close();
    await super.close();
  }

  void phoneStateListener(dynamic phoneState) {
    phoneFormFieldWithVerificationButtonHandler.phoneListener();
  }

  void phoneControllerListener() {
    phoneFormFieldWithVerificationButtonHandler.phoneListener();
  }

  void phoneListener() =>
      phoneFormFieldWithVerificationButtonHandler.phoneListener();

  Future<void> verifyPhone() =>
      phoneFormFieldWithVerificationButtonHandler.verifyPhone();

  void backFromVerifyingPageWithoutVerifying() =>
      phoneFormFieldWithVerificationButtonHandler
          .backFromVerifyingPageWithoutVerifying();

  void successVerifyPhone() =>
      phoneFormFieldWithVerificationButtonHandler.successVerifyPhone();
}
