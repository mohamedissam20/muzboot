import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

class PhoneFormFieldWithVerificationButtonHandler {
  final PhoneFormFieldWithVerificationButtonCubit cubit;

  StreamSubscription? phoneStateSubscription;
  void Function()? phoneControllerListener;
  int verificationAttempt = 0;
  String? lastPhoneInputKey;

  PhoneFormFieldWithVerificationButtonHandler(this.cubit);

  void subscribe() {
    phoneStateSubscription?.cancel();
    phoneStateSubscription = cubit.phoneFormFieldCubit.stream.listen((
      phoneState,
    ) {
      if (cubit.isClosed) return;
      phoneListener();
    });

    phoneControllerListener ??= () {
      if (cubit.isClosed) return;
      cubit.phoneFormFieldCubit.onChangePhoneButDoNotAffectsState();
      phoneListener();
    };

    cubit.phoneFormFieldCubit.controller.addListener(phoneControllerListener!);
  }

  void phoneListener() {
    if (cubit.isClosed) return;

    final String currentInputKey =
        '${cubit.phoneFormFieldCubit.state.countryCode}:${cubit.phoneFormFieldCubit.controller.text}';
    if (lastPhoneInputKey != currentInputKey) {
      lastPhoneInputKey = currentInputKey;
      verificationAttempt++;
    }

    if (!AppConstants.appCubit.state.verifiedPhones.contains(
      cubit.phoneFormFieldCubit.theCompletePhoneNumber,
    )) {
      cubit.updatePhoneState(
        phoneVerificationStatus: PhoneVerificationStatus.notVerified,
        disablePhoneVerificationButton:
            !cubit.phoneFormFieldCubit.isValidPhoneLength,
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
        '${cubit.phoneFormFieldCubit.state.countryCode}:${cubit.phoneFormFieldCubit.controller.text}';

    final Either<Failure, bool> availabilityResult = await cubit
        .phoneFormFieldCubit
        .isPhoneAvailable(
          startLoading: () {
            if (cubit.isClosed) return;
            cubit.setVerifyingState();
          },
        );

    if (cubit.isClosed ||
        attempt != verificationAttempt ||
        inputKey !=
            '${cubit.phoneFormFieldCubit.state.countryCode}:${cubit.phoneFormFieldCubit.controller.text}') {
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
    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(
        verifiedPhones: List<String>.from(AppConstants.appCubit.state.verifiedPhones)..add(cubit.phoneFormFieldCubit.theCompletePhoneNumber),
      ),
    );
    cubit.updatePhoneState(
      phoneVerificationStatus: PhoneVerificationStatus.verified,
      disablePhoneVerificationButton: true,
    );
  }

  Future<void> dispose() async {
    await phoneStateSubscription?.cancel();
    phoneStateSubscription = null;
    if (phoneControllerListener != null) {
      cubit.phoneFormFieldCubit.controller.removeListener(
        phoneControllerListener!,
      );
    }
  }
}
