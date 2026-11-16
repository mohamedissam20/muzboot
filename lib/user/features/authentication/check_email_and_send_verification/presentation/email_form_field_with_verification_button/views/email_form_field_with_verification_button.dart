import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/routes.dart';

import '../../../../../../core/text_form_fields/conditional_email_form_field/conditional_email_form_field.dart';
import '../../check_email/screen/check_mail_screen.dart';
import '../controller/email_form_field_with_verification_button_cubit.dart';
import '../controller/email_form_field_with_verification_button_states.dart';

class EmailFormFieldWithVerificationButton extends StatelessWidget {
  final EmailFormFieldWithVerificationButtonCubit cubit;
  final bool isEmailMustBeExists;
  final bool isStartLoadingPage;

  const EmailFormFieldWithVerificationButton({super.key, required this.cubit, required this.isEmailMustBeExists, required this.isStartLoadingPage});

  @override
  Widget build(BuildContext navigatorContext) {
    return RouteReturnListener(
      onRouteReturn: cubit.controlButtonState,
      child: BlocProvider.value(
        value: cubit,
        child: BlocListener<EmailFormFieldWithVerificationButtonCubit, EmailFormFieldWithVerificationButtonStates>(
          listener: (BuildContext listenerContext, EmailFormFieldWithVerificationButtonStates state) async {
            if (state is VerifyEmailState) {
              navigatorContext.push(
                Routes.checkMailScreen,
                extra: EmailParametersModel(email: cubit.emailFormFieldCubit.controller.text.trim(), isComingFromForgetPasswordScreen: isEmailMustBeExists),
              );

              cubit.controlButtonState();
            }
          },
          child: BlocSelector<EmailFormFieldWithVerificationButtonCubit, EmailFormFieldWithVerificationButtonStates, ({bool disableEmailVerificationButton, EmailVerificationStatus emailVerificationStatus})>(
            selector: (EmailFormFieldWithVerificationButtonStates state) {
              return (disableEmailVerificationButton: state.disableEmailVerificationButton, emailVerificationStatus: state.emailVerificationStatus);
            },
            builder: (BuildContext context, ({bool disableEmailVerificationButton, EmailVerificationStatus emailVerificationStatus}) state) {
              final bool isEmailVerified = state.emailVerificationStatus == EmailVerificationStatus.verified;
              final bool isEmailNotVerified = state.emailVerificationStatus == EmailVerificationStatus.notVerified;
              final bool isEmailVerifying = state.emailVerificationStatus == EmailVerificationStatus.verifying;
              final bool isEmailFieldEnabled = !isEmailVerifying && !isStartLoadingPage;
              final bool isVerificationBlocked = isEmailVerifying || (state.disableEmailVerificationButton && isEmailNotVerified);

              final VoidCallback? buttonAction;
              if (isVerificationBlocked) {
                buttonAction = null;
              } else if (state.disableEmailVerificationButton) {
                buttonAction = () {
                  if (isEmailMustBeExists) {
                    navigatorContext.push(Routes.resetPasswordScreen, extra: cubit.emailFormFieldCubit.controller.text.trim());
                  } else {
                    navigatorContext.push(Routes.createAccountScreen, extra: cubit.emailFormFieldCubit.controller.text.trim());
                  }
                };
              } else {
                buttonAction = () async {
                  FocusScope.of(context).unfocus();
                  await cubit.verifyEmail(isEmailShouldBeExists: isEmailMustBeExists);
                };
              }

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [ConditionalEmailFormField(cubit: cubit.emailFormFieldCubit, isEnabled: isEmailFieldEnabled, isEmailMustBeExists: isEmailMustBeExists)],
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
                        child: ScaleTransition(scale: animation, child: child),
                      );
                    },
                    child: SharedButton(
                      key: ValueKey(state.emailVerificationStatus),
                      text: isEmailVerified
                          ? 'Continue'
                          : isEmailNotVerified
                          ? state.disableEmailVerificationButton
                          ? 'Enter a valid email address'
                          : 'Send verification code'
                          : 'Checking email…',
                      icon: isEmailVerified
                          ? Icons.arrow_forward_rounded
                          : isEmailNotVerified
                          ? Icons.mark_email_read_outlined
                          : null,
                      isLoading: isEmailVerifying,
                      isSuccess: isEmailVerified,
                      func: buttonAction,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
