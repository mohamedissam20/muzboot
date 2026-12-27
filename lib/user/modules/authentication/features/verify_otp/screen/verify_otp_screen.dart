import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_states.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/screen/reset_password_screen.dart';


class VerifyOtpScreenParameters {
  final String email;
  final VerifyOtpFlow flow;
  final String? registrationAttemptId;

  const VerifyOtpScreenParameters({required this.email, required this.flow, this.registrationAttemptId});
}

class VerifyOtpScreen extends StatelessWidget {
  final String email;
  final VerifyOtpFlow flow;
  final String? registrationAttemptId;
  final AppNavigatorObserver? rootNavigatorObserver;

  const VerifyOtpScreen({super.key, required this.email, required this.flow, this.rootNavigatorObserver, this.registrationAttemptId});

  @override
  Widget build(BuildContext navigationContext) {
    final bool isPasswordRecovery = flow == VerifyOtpFlow.passwordRecovery;

    final VerifyOtpCubit cubit = navigationContext.read<VerifyOtpCubit>();

    final Widget screen = BlocListener<VerifyOtpCubit, VerifyOtpStates>(
      listener: (BuildContext listenerContext, VerifyOtpStates state) async {
        if (state is NavigateToHomeAfterEmailVerification) {
          final bool registrationBelongsToEarlierAttempt = flow == VerifyOtpFlow.signUp && registrationAttemptId != null && state.authenticationUserEntity.registrationAttemptId != registrationAttemptId;
          if (registrationBelongsToEarlierAttempt) {
            final bool shouldContinue = await showExistingAccountDialog(listenerContext);
            if (!listenerContext.mounted || !shouldContinue) return;
          }
          final AuthenticationUserEntity authenticationUserEntity = state.authenticationUserEntity;
          RouteSessionResetManager.resetTo(ApplicationRoutePaths.destinationForUser(authenticationUserEntity), extra: ApplicationEntry.forUser(authenticationUserEntity));
        } else if (state is NavigateToResetPasswordAfterRecovery) {
          listenerContext.push(
            AuthenticationRoutePaths.resetPasswordScreen,
            extra: ResetPasswordScreenParameters(email: state.email, accessToken: state.accessToken),
          );
        }
      },
      child: BlocSelector<VerifyOtpCubit, VerifyOtpStates, ({bool isVerifyingCode, bool isResendingCode, bool isAnyActionLoading, int seconds, bool activeContinueButton, bool clearText, String? errorMessage})>(
        selector: (VerifyOtpStates state) => (isVerifyingCode: state.isVerifyingCode, isResendingCode: state.isResendingCode, isAnyActionLoading: state.isAnyActionLoading, seconds: state.seconds, activeContinueButton: state.activeContinueButton, clearText: state.clearText, errorMessage: state.errorMessage),
        builder: (BuildContext screenContext, ({bool isVerifyingCode, bool isResendingCode, bool isAnyActionLoading, int seconds, bool activeContinueButton, bool clearText, String? errorMessage}) state) {
          return VerificationScreenBody(
            startLoading: state.isAnyActionLoading,
            continueIsLoading: state.isVerifyingCode,
            resendIsLoading: state.isResendingCode,
            seconds: state.seconds,
            activeContinueButton: state.activeContinueButton,
            clearText: state.clearText,
            errorMessage: state.errorMessage,
            lottieName: 'emailVerificationLottie',
            title: isPasswordRecovery ? 'Check your email' : 'Verify your email',
            bodyText: isPasswordRecovery ? 'If this email is registered with us, a verification code has been sent. Please check your inbox.' : 'Enter the 6-digit code sent to $email to verify your email and continue.',
            footnoteMessage: 'For your security, never share this code.',
            changeText: 'Change email',
            onChangeTap: () async {
              final bool? shouldGoBack = await showBackConfirmationDialog(
                context: navigationContext,
              );
              if (!navigationContext.mounted || shouldGoBack != true) return;
              navigationContext.pop();
            },
            onCodeChanged: cubit.onCodeChanged,
            onCodeComplete: cubit.onCodeComplete,
            onResendTap: cubit.resendCode,
            onContinueTap: cubit.verifyCode,
            secondaryAction: isPasswordRecovery
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Already have a verified account? A sign-up code may not arrive. Use Forgot password to regain access.',
                        textAlign: TextAlign.center,
                        style: Theme.of(screenContext).textTheme.bodySmall?.copyWith(color: Theme.of(screenContext).colorScheme.onSurfaceVariant, height: 1.4),
                      ),
                      SizedBox(height: 2.h),
                      TextButton.icon(
                        onPressed: state.isAnyActionLoading ? null : () => screenContext.pushReplacement(AuthenticationRoutePaths.forgetPasswordScreen, extra: email),
                        icon: const Icon(Icons.lock_reset_rounded),
                        label: const Text('Forgot password?'),
                      ),
                    ],
                  ),
          );
        },
      ),
    );

    final AppNavigatorObserver? routeObserver = rootNavigatorObserver;
    if (routeObserver == null) return screen;

    return RouteReturnListener(
      routeObserver: routeObserver,
      onRouteReturn: cubit.stopLoading,
      child: screen,
    );
  }

  Future<bool> showExistingAccountDialog(BuildContext context) async {
    final bool? shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final ColorScheme colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: colors.tertiaryContainer, shape: BoxShape.circle),
            child: Icon(Icons.mark_email_read_outlined, color: colors.onTertiaryContainer),
          ),
          title: const Text('This email is already registered'),
          content: const Text('This email already has an account. The password entered in this sign-up attempt was not applied. You are now signed in after verifying this email; use your original password the next time you sign in.', textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [FilledButton.icon(onPressed: () => Navigator.of(dialogContext).pop(true), icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Continue'))],
        );
      },
    );
    return shouldContinue == true;
  }
}
