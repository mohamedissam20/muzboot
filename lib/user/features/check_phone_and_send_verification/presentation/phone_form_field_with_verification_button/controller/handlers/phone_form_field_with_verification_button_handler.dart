import 'dart:async';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

class PhoneFormFieldWithVerificationButtonHandler {
  final PhoneFormFieldWithVerificationButtonCubit _cubit;

  StreamSubscription? phoneStateSubscription;
  void Function()? phoneControllerListener;
  int _verificationAttempt = 0;
  String? _lastPhoneInputKey;

  PhoneFormFieldWithVerificationButtonHandler(this._cubit);

  void subscribe() {
    phoneStateSubscription?.cancel();
    phoneStateSubscription = _cubit.phoneFormFieldCubit.stream.listen((
      phoneState,
    ) {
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

    final phoneCubit = _cubit.phoneFormFieldCubit;
    final currentInputKey =
        '${phoneCubit.state.countryCode}:${phoneCubit.controller.text}';
    if (_lastPhoneInputKey != currentInputKey) {
      _lastPhoneInputKey = currentInputKey;
      _verificationAttempt++;
    }

    if (!AppConstants.verifiedPhones.contains(
      phoneCubit.theCompletePhoneNumber,
    )) {
      _cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
        disablePhoneVerificationButton: !phoneCubit.isValidPhoneLength,
      );
      return;
    }

    _cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> verifyPhone() async {
    if (_cubit.isClosed ||
        _cubit.state.phoneVerificationStatus ==
            PhoneVerificationStatus.verifying ||
        _cubit.state.phoneVerificationStatus ==
            PhoneVerificationStatus.verified ||
        _cubit.state.disablePhoneVerificationButton) {
      return;
    }

    final attempt = ++_verificationAttempt;
    final inputKey =
        '${_cubit.phoneFormFieldCubit.state.countryCode}:${_cubit.phoneFormFieldCubit.controller.text}';

    final isAvailable = await _cubit.phoneFormFieldCubit.isPhoneAvailable(
      startLoading: () {
        if (_cubit.isClosed) return;
        _cubit.setVerifyingState();
      },
    );

    if (_cubit.isClosed ||
        attempt != _verificationAttempt ||
        inputKey !=
            '${_cubit.phoneFormFieldCubit.state.countryCode}:${_cubit.phoneFormFieldCubit.controller.text}') {
      return;
    }

    if (!isAvailable) {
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
    AppConstants.verifiedPhones.add(
      _cubit.phoneFormFieldCubit.theCompletePhoneNumber,
    );
    _cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> dispose() async {
    final subscription = phoneStateSubscription;
    phoneStateSubscription = null;
    if (phoneControllerListener != null) {
      _cubit.phoneFormFieldCubit.controller.removeListener(
        phoneControllerListener!,
      );
    }
    await subscription?.cancel();
  }
}
