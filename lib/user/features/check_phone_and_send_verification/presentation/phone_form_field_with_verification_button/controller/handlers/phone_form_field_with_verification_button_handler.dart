import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/cubit/unique_phone_form_field_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

class PhoneFormFieldWithVerificationButtonHandler {
  final PhoneFormFieldWithVerificationButtonCubit cubit;

  StreamSubscription<UniquePhoneFormFieldStates>? phoneStateSubscription;
  int verificationAttempt = 0;
  String? lastPhoneInputKey;

  PhoneFormFieldWithVerificationButtonHandler(this.cubit) {
    phoneStateSubscription = cubit.uniquePhoneFormFieldCubit.stream.listen(
      phoneStateListener,
    );
    cubit.uniquePhoneFormFieldCubit.controller.addListener(phoneControllerListener);
  }

  void phoneControllerListener() {
    if (cubit.isClosed) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cubit.isClosed) return;

      final String currentInputKey =
          '${cubit.uniquePhoneFormFieldCubit.state.countryCode}:${cubit.uniquePhoneFormFieldCubit.controller.text}';
      if (lastPhoneInputKey == currentInputKey) return;

      phoneListener();
    });
  }

  void phoneStateListener(UniquePhoneFormFieldStates phoneState) {
    if (cubit.isClosed) return;
    phoneListener();
  }

  void phoneListener() {
    if (cubit.isClosed) return;

    final String currentInputKey =
        '${cubit.uniquePhoneFormFieldCubit.state.countryCode}:${cubit.uniquePhoneFormFieldCubit.controller.text}';
    if (lastPhoneInputKey != currentInputKey) {
      lastPhoneInputKey = currentInputKey;
      verificationAttempt++;
    }

    if (!AppConstants.verifiedPhones.contains(
      cubit.uniquePhoneFormFieldCubit.theCompletePhoneNumber,
    )) {
      cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
        disablePhoneVerificationButton:
            !cubit.uniquePhoneFormFieldCubit.isValidPhoneLength,
      );
      return;
    }

    cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> verifyPhone() async {
    if (cubit.isClosed ||
        cubit.state.phoneVerificationStatus ==
            PhoneVerificationStatus.verifying ||
        cubit.state.phoneVerificationStatus ==
            PhoneVerificationStatus.verified ||
        cubit.state.disablePhoneVerificationButton) {
      return;
    }

    final int attempt = ++verificationAttempt;
    final String inputKey =
        '${cubit.uniquePhoneFormFieldCubit.state.countryCode}:${cubit.uniquePhoneFormFieldCubit.controller.text}';

    final Either<Failure, bool> availabilityResult = await cubit
        .uniquePhoneFormFieldCubit
        .isPhoneAvailable(
          startLoading: () {
            if (cubit.isClosed) return;
            cubit.setVerifyingState();
          },
        );

    if (cubit.isClosed ||
        attempt != verificationAttempt ||
        inputKey !=
            '${cubit.uniquePhoneFormFieldCubit.state.countryCode}:${cubit.uniquePhoneFormFieldCubit.controller.text}') {
      return;
    }

    if (availabilityResult.isLeft()) {
      final Failure failure = availabilityResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(text: failure.message, state: ToastStates.error);
      cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
      );
      return;
    }

    if (!availabilityResult.getOrElse(() => throw Exception())) {
      cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
      );
      return;
    }

    cubit.notifyVerifyPhoneState();
  }

  void backFromVerifyingPageWithoutVerifying() {
    if (cubit.isClosed) return;
    cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.notVerified,
    );
  }

  void successVerifyPhone() {
    if (cubit.isClosed) return;
    AppConstants.verifiedPhones.add(
      cubit.uniquePhoneFormFieldCubit.theCompletePhoneNumber,
    );
    cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> dispose() async {
    await phoneStateSubscription?.cancel();
    phoneStateSubscription = null;
    cubit.uniquePhoneFormFieldCubit.controller.removeListener(
      phoneControllerListener,
    );
  }
}
