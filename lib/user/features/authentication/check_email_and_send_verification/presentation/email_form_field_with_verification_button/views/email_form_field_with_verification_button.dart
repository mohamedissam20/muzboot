import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    if (!isStartLoadingPage) {
      cubit.controlButtonState(isDelayed: cubit.state is VerifyEmailState);
    }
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
                    navigatorContext.push(
                      Routes.checkMailScreen,
                      extra: EmailParametersModel(
                        email: cubit.emailFormFieldCubit.controller.text.trim(),
                        isComingFromForgetPasswordScreen: isEmailMustBeExists,
                      ),
                    );

                    cubit.controlButtonState(
                      isDelayed: cubit.state is VerifyEmailState,
                    );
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
                                                EmailVerificationStatus
                                                    .verifying && !isStartLoadingPage,
                                        isEmailMustBeExists: isEmailMustBeExists,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                                );
                              },
                              child:
                                  state.emailVerificationStatus ==
                                      EmailVerificationStatus.verifying
                                  ? const SizedBox(
                                      key: ValueKey('loading'),
                                      child: CircularProgressIndicator(),
                                    )
                                  : SizedBox(
                                      key: ValueKey('button'),
                                      child: SharedButton(
                                        text: switch (state
                                            .emailVerificationStatus) {
                                          EmailVerificationStatus.verified =>
                                            "next",
                                          EmailVerificationStatus.notVerified =>
                                            state.disableEmailVerificationButton
                                                ? "enter right email format"
                                                : "verify",
                                          EmailVerificationStatus.verifying =>
                                            "Verifying...",
                                        },
                                        func:
                                            state.emailVerificationStatus ==
                                                EmailVerificationStatus
                                                    .verifying
                                            ? null
                                            : state
                                                  .disableEmailVerificationButton
                                            ? state.emailVerificationStatus ==
                                                      EmailVerificationStatus
                                                          .notVerified
                                                  ? null
                                                  : () {
                                                      if (isEmailMustBeExists) {
                                                        navigatorContext.push(
                                                          Routes
                                                              .resetPasswordScreen,
                                                          extra: cubit
                                                              .emailFormFieldCubit
                                                              .controller
                                                              .text
                                                              .trim(),
                                                        );
                                                      } else {
                                                        navigatorContext.push(
                                                          Routes
                                                              .createAccountScreen,
                                                          extra: cubit
                                                              .emailFormFieldCubit
                                                              .controller
                                                              .text
                                                              .trim(),
                                                        );
                                                      }
                                                    }
                                            : () async {
                                                FocusScope.of(
                                                  context,
                                                ).unfocus();
                                                await cubit.verifyEmail(
                                                  isEmailShouldBeExists:
                                                      isEmailMustBeExists,
                                                );
                                              },
                                      ),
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
