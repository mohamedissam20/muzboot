import 'dart:async';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

class PhoneFormFieldWithVerificationButtonHandler {
  final PhoneFormFieldWithVerificationButtonCubit _cubit;

  StreamSubscription? phoneStateSubscription;
  void Function()? phoneControllerListener;

  PhoneFormFieldWithVerificationButtonHandler(this._cubit);

  void subscribe() {
    phoneStateSubscription?.cancel();
    phoneStateSubscription = _cubit.phoneFormFieldCubit.stream.listen((phoneState) {
      if (_cubit.isClosed) return;
      phoneListener();
    });

    phoneControllerListener ??= () {
      if (_cubit.isClosed) return;
      _cubit.phoneFormFieldCubit.onChangePhoneButDoNotAffectsState();
      phoneListener();
    };

    _cubit.phoneFormFieldCubit.controller.addListener(phoneControllerListener!);
  }

  void phoneListener() {
    if (_cubit.isClosed) return;

    if (!AppConstants.verifiedPhones.contains(
      _cubit.phoneFormFieldCubit.theCompletePhoneNumber,
    )) {
      _cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
        disablePhoneVerificationButton:
            !_cubit.phoneFormFieldCubit.isValidPhoneLength,
      );
      return;
    }

    _cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> verifyPhone() async {
    if (_cubit.isClosed) return;

    final isVerified = await _cubit.phoneFormFieldCubit.isPhoneExists(
      startLoading: () {
        if (_cubit.isClosed) return;
        _cubit.setVerifyingState();
      },
    );

    if (_cubit.isClosed) return;

    if (!isVerified) {
      _cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
      );
      return;
    }

    _cubit.notifyVerifyPhoneState();
  }

  void backFromVerifyingPageWithoutVerifying() {
    if (_cubit.isClosed) return;
    _cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.notVerified,
    );
  }

  void successVerifyPhone() {
    if (_cubit.isClosed) return;
    AppConstants.verifiedPhones.add(_cubit.phoneFormFieldCubit.theCompletePhoneNumber);
    _cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  void dispose() {
    phoneStateSubscription?.cancel();
    if (phoneControllerListener != null) {
      _cubit.phoneFormFieldCubit.controller.removeListener(phoneControllerListener!);
    }
  }
}
