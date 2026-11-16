import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import '../../../../../core/text_form_fields/phone_form_field/phone_form_field.dart';
import '../controller/phone_form_field_with_verification_button_cubit.dart';
import '../controller/phone_form_field_with_verification_button_states.dart';
import 'package:go_router/go_router.dart';

class PhoneFormFieldWithVerificationButton extends StatelessWidget {
  final bool startLoading;
  final PhoneFormFieldWithVerificationButtonCubit cubit;

  const PhoneFormFieldWithVerificationButton({
    super.key,
    required this.cubit,
    required this.startLoading,
  });

  @override
  Widget build(BuildContext navigatorContext) {
    return BlocProvider.value(
      value: cubit,
      child:
          BlocListener<
            PhoneFormFieldWithVerificationButtonCubit,
            PhoneFormFieldWithVerificationButtonStates
          >(
            listener:
                (
                  BuildContext listenerContext,
                  PhoneFormFieldWithVerificationButtonStates state,
                ) async {
                  if (state is VerifyPhoneState) {
                    final result = await navigatorContext.push(
                      Routes.checkPhoneScreen,
                      extra: cubit.phoneFormFieldCubit.theCompletePhoneNumber,
                    );

                    if (result != null) {
                      cubit.successVerifyPhone();
                    } else {
                      cubit.backFromVerifyingPageWithoutVerifying();
                    }
                  }
                },
            child:
                BlocSelector<
                  PhoneFormFieldWithVerificationButtonCubit,
                  PhoneFormFieldWithVerificationButtonStates,
                  ({
                    bool disablePhoneVerificationButton,
                    PhoneVerificationStatus phoneVerificationStatus,
                  })
                >(
                  selector: (PhoneFormFieldWithVerificationButtonStates state) {
                    return (
                      disablePhoneVerificationButton:
                          state.disablePhoneVerificationButton,
                      phoneVerificationStatus: state.phoneVerificationStatus,
                    );
                  },
                  builder:
                      (
                        BuildContext context,
                        ({
                          bool disablePhoneVerificationButton,
                          PhoneVerificationStatus phoneVerificationStatus,
                        })
                        state,
                      ) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      PhoneFormField(
                                        cubit: cubit.phoneFormFieldCubit,
                                        isEnabled:
                                            state.phoneVerificationStatus !=
                                                PhoneVerificationStatus
                                                    .verifying &&
                                            !startLoading,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            BlocSelector<AppCubit, AppStates, List<String>>(
                              selector: (AppStates appState) =>
                                  appState.verifiedPhones,
                              builder:
                                  (
                                    BuildContext buttonContext,
                                    List<String> verifiedPhones,
                                  ) {
                                    final String phone = cubit
                                        .phoneFormFieldCubit
                                        .theCompletePhoneNumber;
                                    final bool isCurrentPhoneVerified =
                                        verifiedPhones.contains(phone);
                                    final PhoneVerificationStatus buttonStatus =
                                        state.phoneVerificationStatus ==
                                            PhoneVerificationStatus.verifying
                                        ? PhoneVerificationStatus.verifying
                                        : isCurrentPhoneVerified
                                        ? PhoneVerificationStatus.verified
                                        : PhoneVerificationStatus.notVerified;
                                    final bool
                                    isPhoneVerificationButtonDisabled =
                                        isCurrentPhoneVerified ||
                                        state.disablePhoneVerificationButton;

                                    return AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      child: SharedButton(
                                        key: ValueKey(buttonStatus),
                                        text: switch (buttonStatus) {
                                          PhoneVerificationStatus.verified =>
                                            'Phone verified',
                                          PhoneVerificationStatus.notVerified =>
                                            isPhoneVerificationButtonDisabled
                                                ? 'Enter a valid mobile number'
                                                : 'Send SMS code',
                                          PhoneVerificationStatus.verifying =>
                                            'Checking number…',
                                        },
                                        icon: switch (buttonStatus) {
                                          PhoneVerificationStatus.verified =>
                                            Icons.check_circle_outline_rounded,
                                          PhoneVerificationStatus.notVerified =>
                                            Icons.sms_outlined,
                                          PhoneVerificationStatus.verifying =>
                                            null,
                                        },
                                        isLoading:
                                            buttonStatus ==
                                            PhoneVerificationStatus.verifying,
                                        isSuccess:
                                            buttonStatus ==
                                            PhoneVerificationStatus.verified,
                                        func:
                                            buttonStatus ==
                                                    PhoneVerificationStatus
                                                        .verifying ||
                                                isPhoneVerificationButtonDisabled
                                            ? null
                                            : () async {
                                                FocusScope.of(
                                                  buttonContext,
                                                ).unfocus();
                                                await cubit.verifyPhone();
                                              },
                                      ),
                                    );
                                  },
                            ),
                          ],
                        );
                      },
                ),
          ),
    );
  }
}
