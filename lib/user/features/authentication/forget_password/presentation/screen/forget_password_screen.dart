import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/presentation.dart'
    show EmailFormFieldWithVerificationButton, EmailParametersModel;

import '../controller/forget_password_cubit.dart';
import '../controller/forget_password_states.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<ForgetPasswordCubit, ForgetPasswordStates>(
      listener: (BuildContext context, ForgetPasswordStates state) {
        if (state is SuccessfulState) {
          context.push(
            Routes.checkMailScreen,
            extra: EmailParametersModel(
              email: state.email,
              isComingFromForgetPasswordScreen: true,
            ),
          );
        }
      },
      child: BlocSelector<ForgetPasswordCubit, ForgetPasswordStates, bool>(
        selector: (ForgetPasswordStates state) => state.startLoading,
        builder: (BuildContext context, bool startLoading) => BackScreen(
          showBackDialog: true,
          blockBackWhileLoading: startLoading,
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Go back',
                onPressed: startLoading
                    ? null
                    : () => handleBack(
                        showBackDialog: true,
                        navigationContext: context,
                      ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Forgot password'),
            ),
            body: AuthenticationPageContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (startLoading) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99.r),
                      child: const LinearProgressIndicator(minHeight: 3),
                    ),
                    SizedBox(height: 14.h),
                  ],
                  const Center(
                    child: AuthenticationMotionBadge(
                      lottieName: 'forgetPasswordLottie',
                    ),
                  ),
                  SizedBox(height: 22.h),
                  const AuthenticationIntro(
                    title: 'Forgot your password?',
                    subtitle:
                        'Enter the email address linked to your account. We’ll help you get back in.',
                  ),
                  SizedBox(height: 20.h),
                  AuthenticationPanel(
                    padding: EdgeInsets.all(20.r),
                    child: const ForgetPasswordFieldAndButton(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgetPasswordFieldAndButton extends StatelessWidget {
  const ForgetPasswordFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final ForgetPasswordCubit cubit = context.read<ForgetPasswordCubit>();
    return BlocSelector<ForgetPasswordCubit, ForgetPasswordStates, bool>(
      selector: (ForgetPasswordStates state) => state.startLoading,
      builder: (BuildContext context, bool startLoading) =>
          EmailFormFieldWithVerificationButton(
            cubit: cubit.emailCubit,
            isEmailMustBeExists: true,
            isStartLoadingPage: startLoading,
          ),
    );
  }
}
