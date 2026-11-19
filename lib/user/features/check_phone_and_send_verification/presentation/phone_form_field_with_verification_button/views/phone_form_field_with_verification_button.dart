import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import '../../../../../core/text_form_fields/unique_phone_form_field/unique_phone_form_field.dart';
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
                      extra: cubit.uniquePhoneFormFieldCubit.theCompletePhoneNumber,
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
                                      UniquePhoneFormField(
                                        cubit: cubit.uniquePhoneFormFieldCubit,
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
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: SharedButton(
                                key: ValueKey(state.phoneVerificationStatus),
                                text: switch (state.phoneVerificationStatus) {
                                  PhoneVerificationStatus.verified =>
                                    'Phone verified',
                                  PhoneVerificationStatus.notVerified =>
                                    state.disablePhoneVerificationButton
                                        ? 'Enter a valid mobile number'
                                        : 'Send SMS code',
                                  PhoneVerificationStatus.verifying =>
                                    'Checking number…',
                                },
                                icon: switch (state.phoneVerificationStatus) {
                                  PhoneVerificationStatus.verified =>
                                    Icons.check_circle_outline_rounded,
                                  PhoneVerificationStatus.notVerified =>
                                    Icons.sms_outlined,
                                  PhoneVerificationStatus.verifying => null,
                                },
                                isLoading:
                                    state.phoneVerificationStatus ==
                                    PhoneVerificationStatus.verifying,
                                isSuccess:
                                    state.phoneVerificationStatus ==
                                    PhoneVerificationStatus.verified,
                                func:
                                    state.phoneVerificationStatus ==
                                            PhoneVerificationStatus.verifying ||
                                        state.disablePhoneVerificationButton
                                    ? null
                                    : () async {
                                        FocusScope.of(context).unfocus();
                                        await cubit.verifyPhone();
                                      },
                              ),
                            ),
                          ],
                        );
                      },
                ),
          ),
    );
  }
}
