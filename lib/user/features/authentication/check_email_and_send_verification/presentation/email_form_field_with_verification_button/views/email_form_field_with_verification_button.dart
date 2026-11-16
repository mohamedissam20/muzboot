import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import '../../check_email/screen/check_mail_screen.dart';
import '../../../../../../core/text_form_fields/conditional_email_form_field/conditional_email_form_field.dart';
import '../controller/email_form_field_with_verification_button_cubit.dart';
import '../controller/email_form_field_with_verification_button_states.dart';
import 'package:go_router/go_router.dart';

class EmailFormFieldWithVerificationButton extends StatelessWidget {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  final bool isEmailMustBeExists;
  final bool isStartLoadingPage;

  const EmailFormFieldWithVerificationButton({
    super.key,
    required this.cubit,
    required this.isEmailMustBeExists,
    required this.isStartLoadingPage,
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
                ) {
                  if (state is VerifyEmailState) {
                    final String email = cubit
                        .emailFormFieldCubit
                        .controller
                        .text
                        .trim();
                    final bool isEmailVerified = listenerContext
                        .read<AppCubit>()
                        .state
                        .verifiedEmails
                        .contains(email);

                    if (isEmailMustBeExists && isEmailVerified) {
                      navigatorContext.push(
                        Routes.resetPasswordScreen,
                        extra: email,
                      );
                    } else {
                      navigatorContext.push(
                        Routes.checkMailScreen,
                        extra: EmailParametersModel(
                          email: email,
                          isComingFromForgetPasswordScreen: isEmailMustBeExists,
                        ),
                      );
                    }

                    cubit.controlButtonState(isDelayed: true);
                  }
                },
            child:
                BlocSelector<
                  EmailFormFieldWithVerificationButtonCubit,
                  EmailFormFieldWithVerificationButtonStates,
                  EmailVerificationStatus
                >(
                  selector:
                      (EmailFormFieldWithVerificationButtonStates state) =>
                          state.emailVerificationStatus,
                  builder:
                      (
                        BuildContext context,
                        EmailVerificationStatus emailVerificationStatus,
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
                                            emailVerificationStatus !=
                                                EmailVerificationStatus
                                                    .verifying &&
                                            !isStartLoadingPage,
                                        isEmailMustBeExists:
                                            isEmailMustBeExists,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            BlocSelector<AppCubit, AppStates, List<String>>(
                              selector: (AppStates appState) =>
                                  appState.verifiedEmails,
                              builder:
                                  (
                                    BuildContext buttonContext,
                                    List<String> verifiedEmails,
                                  ) {
                                    final String email = cubit
                                        .emailFormFieldCubit
                                        .controller
                                        .text
                                        .trim();
                                    final bool isCurrentEmailVerified =
                                        verifiedEmails.contains(email) &&
                                        cubit
                                            .emailFormFieldCubit
                                            .state
                                            .isValidField;
                                    final EmailVerificationStatus buttonStatus =
                                        emailVerificationStatus ==
                                            EmailVerificationStatus.verifying
                                        ? EmailVerificationStatus.verifying
                                        : isCurrentEmailVerified
                                        ? EmailVerificationStatus.verified
                                        : EmailVerificationStatus.notVerified;
                                    final bool isEmailFieldInvalid =
                                        !cubit
                                            .emailFormFieldCubit
                                            .isValidEmailFormat ||
                                        !cubit
                                            .emailFormFieldCubit
                                            .state
                                            .isValidField;

                                    return AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      transitionBuilder: (child, animation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: ScaleTransition(
                                            scale: animation,
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: SharedButton(
                                        key: ValueKey(buttonStatus),
                                        text: switch (buttonStatus) {
                                          EmailVerificationStatus.verified =>
                                            'Continue',
                                          EmailVerificationStatus.notVerified =>
                                            isEmailFieldInvalid
                                                ? 'Enter a valid email address'
                                                : 'Send verification code',
                                          EmailVerificationStatus.verifying =>
                                            'Checking email…',
                                        },
                                        icon: switch (buttonStatus) {
                                          EmailVerificationStatus.verified =>
                                            Icons.arrow_forward_rounded,
                                          EmailVerificationStatus.notVerified =>
                                            Icons.mark_email_read_outlined,
                                          EmailVerificationStatus.verifying =>
                                            null,
                                        },
                                        isLoading:
                                            buttonStatus ==
                                            EmailVerificationStatus.verifying,
                                        isSuccess:
                                            buttonStatus ==
                                            EmailVerificationStatus.verified,
                                        func:
                                            buttonStatus ==
                                                EmailVerificationStatus
                                                    .verifying
                                            ? null
                                            : isCurrentEmailVerified
                                            ? isEmailMustBeExists
                                                  ? () async {
                                                      FocusScope.of(
                                                        buttonContext,
                                                      ).unfocus();
                                                      await cubit.verifyEmail(
                                                        isEmailShouldBeExists:
                                                            true,
                                                      );
                                                    }
                                                  : () {
                                                      navigatorContext.push(
                                                        Routes
                                                            .createAccountScreen,
                                                        extra: email,
                                                      );
                                                    }
                                            : isEmailFieldInvalid
                                            ? null
                                            : () async {
                                                FocusScope.of(
                                                  buttonContext,
                                                ).unfocus();
                                                await cubit.verifyEmail(
                                                  isEmailShouldBeExists:
                                                      isEmailMustBeExists,
                                                );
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
