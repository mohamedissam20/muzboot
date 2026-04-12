import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/conditional_email_form_field/conditional_email_form_field.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/shared/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButton extends StatelessWidget {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  final bool isEmailMustBeExists;

  const EmailFormFieldWithVerificationButton({super.key, required this.cubit, required this.isEmailMustBeExists});

  @override
  Widget build(BuildContext navigatorContext) {
    cubit.handleBackToThePage(isDelayed: cubit.state is VerifyEmailState);
    return BlocProvider.value(
      value: cubit,
      child: BlocListener<EmailFormFieldWithVerificationButtonCubit, EmailFormFieldWithVerificationButtonStates>(
        listener: (BuildContext listenerContext, EmailFormFieldWithVerificationButtonStates state) {
          if (state is VerifyEmailState) {
            navigatorContext.push(
              Routes.checkMailScreen,
              extra: EmailParametersModel(email: cubit.emailFormFieldCubit.controller.text.trim(), isComingFromForgetPasswordScreen: isEmailMustBeExists),
            );
          }
        },
        child: BlocSelector<EmailFormFieldWithVerificationButtonCubit, EmailFormFieldWithVerificationButtonStates, ({bool disableEmailVerificationButton, EmailVerificationStatus emailVerificationStatus})>(
          selector: (EmailFormFieldWithVerificationButtonStates state) {
            return (disableEmailVerificationButton: state.disableEmailVerificationButton, emailVerificationStatus: state.emailVerificationStatus);
          },
          builder: (BuildContext context, ({bool disableEmailVerificationButton, EmailVerificationStatus emailVerificationStatus}) state) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [ConditionalEmailFormField(cubit: cubit.emailFormFieldCubit, isEnabled: state.emailVerificationStatus != EmailVerificationStatus.verifying, isEmailMustBeExists: false)],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                SharedButton(
                  text: switch (state.emailVerificationStatus) {
                    EmailVerificationStatus.verified => "next",
                    EmailVerificationStatus.notVerified => state.disableEmailVerificationButton ? "enter right email format" : "verify",
                    EmailVerificationStatus.verifying => "Verifying...",
                  },
                  func: state.emailVerificationStatus == EmailVerificationStatus.verifying
                      ? null
                      : state.disableEmailVerificationButton
                      ? state.emailVerificationStatus == EmailVerificationStatus.notVerified
                            ? null
                            : () {
                                if (isEmailMustBeExists) {
                                  navigatorContext.push(Routes.resetPasswordScreen, extra: cubit.emailFormFieldCubit.controller.text.trim());
                                } else {
                                  navigatorContext.push(Routes.createAccountScreen, extra: cubit.emailFormFieldCubit.controller.text.trim());
                                }
                              }
                      : () async {
                          FocusScope.of(context).unfocus();
                          await cubit.verifyEmail(isEmailShouldBeExists: isEmailMustBeExists);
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
