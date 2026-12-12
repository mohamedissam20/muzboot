import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_routes.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_states.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/screen/reset_password_screen.dart';

import '../../../../../core/router/animations/live_animation_navigation_flags.dart';

class VerifyOtpScreenParameters {
  final String email;
  final VerifyOtpFlow flow;

  const VerifyOtpScreenParameters({required this.email, required this.flow});
}

class VerifyOtpScreen extends StatelessWidget {
  final String email;
  final VerifyOtpFlow flow;

  const VerifyOtpScreen({super.key, required this.email, required this.flow});

  @override
  Widget build(BuildContext navigationContext) {
    final bool isPasswordRecovery = flow == VerifyOtpFlow.passwordRecovery;

    return BlocListener<VerifyOtpCubit, VerifyOtpStates>(
      listener: (BuildContext listenerContext, VerifyOtpStates state) {
        if (state is NavigateToHomeAfterEmailVerification) {
          LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.prepareForStartingAnimation();
          Routes.resetTo(
            AuthenticationRoutes.authenticationTestResultScreen,
            extra: state.authenticationUserEntity,
          );
        } else if (state is NavigateToResetPasswordAfterRecovery) {
          listenerContext.push(
            RoutePaths.resetPasswordScreen,
            extra: ResetPasswordScreenParameters(
              email: state.email,
              accessToken: state.accessToken,
            ),
          );
        }
      },
      child: BlocSelector<VerifyOtpCubit, VerifyOtpStates, ({bool startLoading, int seconds, bool activeContinueButton, bool clearText, String? errorMessage})>(
        selector: (VerifyOtpStates state) => (startLoading: state.startLoading, seconds: state.seconds, activeContinueButton: state.activeContinueButton, clearText: state.clearText, errorMessage: state.errorMessage),
        builder: (BuildContext screenContext, ({bool startLoading, int seconds, bool activeContinueButton, bool clearText, String? errorMessage}) state) {
          final VerifyOtpCubit cubit = screenContext.read<VerifyOtpCubit>();

          return VerificationScreenBody(
            startLoading: state.startLoading,
            seconds: state.seconds,
            activeContinueButton: state.activeContinueButton,
            clearText: state.clearText,
            errorMessage: state.errorMessage,
            lottieName: 'emailVerificationLottie',
            title: isPasswordRecovery ? 'Check your email' : 'Verify your email',
            bodyText: isPasswordRecovery ? 'If this email is registered with us, a verification code has been sent. Please check your inbox.' : 'Enter the 6-digit code sent to $email. After verification, your account will be ready to sign in with your email and password.',
            footnoteMessage: 'For your security, never share this code.',
            changeText: 'Change email',
            onChangeTap: () {
              if (isPasswordRecovery) {
                navigationContext.pushReplacement(RoutePaths.forgetPasswordScreen);
              } else {
                navigationContext.pushReplacement(RoutePaths.registerScreen);
              }
            },
            onCodeChanged: cubit.onCodeChanged,
            onCodeComplete: cubit.onCodeComplete,
            onResendTap: cubit.resendCode,
            onContinueTap: cubit.verifyCode,
          );
        },
      ),
    );
  }
}
