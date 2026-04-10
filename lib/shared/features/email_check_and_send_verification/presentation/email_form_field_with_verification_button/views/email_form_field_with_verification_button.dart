import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/core/routes.dart' as admin_routes;
import 'package:shopping/user/core/routes.dart' as user_routes;
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/conditional_email_form_field/conditional_email_form_field.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButton extends StatelessWidget {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  final bool isUserApp;
  const EmailFormFieldWithVerificationButton({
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
            EmailFormFieldWithVerificationButtonCubit,
            EmailFormFieldWithVerificationButtonStates
          >(
            listener:
                (
                  BuildContext listenerContext,
                  EmailFormFieldWithVerificationButtonStates state,
                ) async {
                  if (state is VerifyEmailState) {
                    final result = await navigatorContext.push(
                      isUserApp
                          ? user_routes.Routes.checkMailScreen
                          : admin_routes.Routes.checkEmailScreen,
                      extra: EmailParametersModel(
                        email: cubit.emailFormFieldCubit.controller.text.trim(),
                        isComingFromForgetPasswordScreen: false,
                      ),
                    );

                    if (result != null) {
                      cubit.successVerifyEmail();
                    } else {
                      cubit.backFromVerifyingPageWithoutVerifying();
                    }
                  }
                },
            child:
                BlocSelector<
                  EmailFormFieldWithVerificationButtonCubit,
                  EmailFormFieldWithVerificationButtonStates,
                  ({
                    bool disableEmailVerificationButton,
                    EmailVerificationStatus emailVerificationStatus,
                  })
                >(
                  selector: (EmailFormFieldWithVerificationButtonStates state) {
                    return (
                      disableEmailVerificationButton:
                          state.disableEmailVerificationButton,
                      emailVerificationStatus: state.emailVerificationStatus,
                    );
                  },
                  builder:
                      (
                        BuildContext context,
                        ({
                          bool disableEmailVerificationButton,
                          EmailVerificationStatus emailVerificationStatus,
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
                                      ConditionalEmailFormField(
                                        cubit: cubit.emailFormFieldCubit,
                                        isEnabled:
                                            state.emailVerificationStatus !=
                                            EmailVerificationStatus.verifying,
                                        isEmailMustBeExists: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            SharedButton(
                              text: switch (state.emailVerificationStatus) {
                                EmailVerificationStatus.verified => "Verified",
                                EmailVerificationStatus.notVerified => "Verify",
                                EmailVerificationStatus.verifying =>
                                  "Verifying...",
                              },
                              func:
                                  state.emailVerificationStatus ==
                                          EmailVerificationStatus.verifying ||
                                      state.disableEmailVerificationButton
                                  ? null
                                  : () async {
                                      FocusScope.of(context).unfocus();
                                      await cubit.verifyEmail();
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
