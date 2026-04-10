import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/core/routes.dart' as admin_routes;
import 'package:shopping/user/core/routes.dart' as user_routes;
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field/phone_form_field.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

class PhoneFormFieldWithVerificationButton extends StatelessWidget {
  final PhoneFormFieldWithVerificationButtonCubit cubit;
  final bool isUserApp;
  const PhoneFormFieldWithVerificationButton({
    super.key,
    required this.cubit,
    required this.isUserApp,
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
                      isUserApp
                          ? user_routes.Routes.checkPhoneScreen
                          : admin_routes.Routes.checkPhoneScreen,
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
                                            PhoneVerificationStatus.verifying,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            SharedButton(
                              text: switch (state.phoneVerificationStatus) {
                                PhoneVerificationStatus.verified => "Verified",
                                PhoneVerificationStatus.notVerified => "Verify",
                                PhoneVerificationStatus.verifying =>
                                  "Verifying...",
                              },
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
                          ],
                        );
                      },
                ),
          ),
    );
  }
}
