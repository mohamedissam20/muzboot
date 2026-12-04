import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/routes.dart';

import '../../../../../../core/text_form_fields/unique_email_form_field/unique_email_form_field.dart';
import '../../check_email/screen/check_mail_screen.dart';
import '../controller/unique_email_form_field_with_verification_button_cubit.dart';
import '../controller/unique_email_form_field_with_verification_button_states.dart';

class UniqueEmailFormFieldWithVerificationButton extends StatelessWidget {
  final UniqueEmailFormFieldWithVerificationButtonCubit cubit;
  final bool isEmailMustBeExists;
  final bool isStartLoadingPage;

  const UniqueEmailFormFieldWithVerificationButton({super.key, required this.cubit, required this.isEmailMustBeExists, required this.isStartLoadingPage});

  @override
  Widget build(BuildContext navigatorContext) {
    return RouteReturnListener(
      onRouteReturn: cubit.controlButtonState,
      child: BlocProvider.value(
        value: cubit,
        child: BlocListener<UniqueEmailFormFieldWithVerificationButtonCubit, UniqueEmailFormFieldWithVerificationButtonStates>(
          listener: (BuildContext listenerContext, UniqueEmailFormFieldWithVerificationButtonStates state) async {
            if (state is VerifyEmailState) {
              navigatorContext.push(
                Routes.checkMailScreen,
                extra: EmailParametersModel(email: cubit.uniqueEmailFormFieldCubit.controller.text.trim(), isComingFromForgetPasswordScreen: isEmailMustBeExists),
              );
            }
          },
          child: BlocSelector<UniqueEmailFormFieldWithVerificationButtonCubit, UniqueEmailFormFieldWithVerificationButtonStates, ({bool disableEmailVerificationButton, EmailVerificationStatus emailVerificationStatus})>(
            selector: (UniqueEmailFormFieldWithVerificationButtonStates state) {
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
                    navigatorContext.push(Routes.resetPasswordScreen, extra: cubit.uniqueEmailFormFieldCubit.controller.text.trim());
                  } else {
                    navigatorContext.push(Routes.createAccountScreen, extra: cubit.uniqueEmailFormFieldCubit.controller.text.trim());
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
                          children: [UniqueEmailFormField(cubit: cubit.uniqueEmailFormFieldCubit, isEnabled: isEmailFieldEnabled, isEmailMustBeExists: isEmailMustBeExists)],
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
