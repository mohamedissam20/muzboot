import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/core/components/authentication_visual_components.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_states.dart';

class ResetPasswordScreenParameters {
  final String email;
  final String accessToken;

  const ResetPasswordScreenParameters({
    required this.email,
    required this.accessToken,
  });
}

class ResetPasswordScreen extends StatelessWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<ResetPasswordCubit, ResetPasswordStates>(
      listener: (BuildContext listenerContext, ResetPasswordStates state) {
        if (state is NavigateToSignInAfterPasswordReset) {
          Navigator.of(listenerContext).popUntil(
            ModalRoute.withName(AuthenticationRoutePaths.registerScreen),
          );
        }
      },
      child: BlocSelector<ResetPasswordCubit, ResetPasswordStates, bool>(
        selector: (ResetPasswordStates state) => state.startLoading,
        builder: (BuildContext screenContext, bool startLoading) {
          final ResetPasswordCubit cubit = screenContext
              .read<ResetPasswordCubit>();
          final ColorScheme colors = Theme.of(screenContext).colorScheme;

          return BackScreen(
            showBackDialog: true,
            blockBackWhileLoading: startLoading,
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                titleSpacing: 12.w,
                leading: IconButton(
                  tooltip: 'Go back',
                  onPressed: startLoading
                      ? null
                      : () => handleBack(
                          showBackDialog: true,
                          navigationContext: screenContext,
                        ),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: startLoading
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
                title: StartSlideFadeAnimationComponent(
                  widgetIndexInAllAnimatedComponents: 1,
                  slideVertically: false,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      true,
                  performTheAnimation: cubit.performAnimation,
                  child: Text(
                    'Reset password',
                    style: Theme.of(screenContext).textTheme.titleLarge,
                  ),
                ),
              ),
              body: AuthenticationPageContent(
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 30.h),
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
                    StartSlideFadeAnimationComponent(
                      widgetIndexInAllAnimatedComponents: 2,
                      slideVertically: false,
                      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                          false,
                      performTheAnimation: cubit.performAnimation,
                      child: const Center(
                        child: AuthenticationMotionBadge(
                          lottieName: 'resetPasswordLottie',
                        ),
                      ),
                    ),
                    SizedBox(height: 22.h),
                    StartSlideFadeAnimationComponent(
                      widgetIndexInAllAnimatedComponents: 3,
                      slideVertically: false,
                      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                          true,
                      performTheAnimation: cubit.performAnimation,
                      child: Column(
                        children: [
                          Text(
                            'PASSWORD RECOVERY',
                            textAlign: TextAlign.center,
                            style: Theme.of(screenContext).textTheme.labelMedium
                                ?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.25,
                                ),
                          ),
                          SizedBox(height: 9.h),
                          AuthenticationIntro(
                            title: 'Create a new password',
                            subtitle:
                                'Choose a new password for $email, then sign in with it.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    AuthenticationPanel(
                      padding: EdgeInsets.all(20.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StartSlideFadeAnimationComponent(
                            widgetIndexInAllAnimatedComponents: 4,
                            slideVertically: false,
                            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                                true,
                            performTheAnimation: cubit.performAnimation,
                            child: PasswordFormField(
                              cubit: cubit.newPasswordCubit,
                              isEnabled: !startLoading,
                              isConfirmPassword: false,
                              hasLabel: true,
                              passwordLabel: 'New password',
                              passwordValidationLabel: 'New password',
                              onValueChanged: cubit.onNewPasswordChanged,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          StartSlideFadeAnimationComponent(
                            widgetIndexInAllAnimatedComponents: 5,
                            slideVertically: false,
                            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                                false,
                            performTheAnimation: cubit.performAnimation,
                            child: PasswordFormField(
                              cubit: cubit.confirmNewPasswordCubit,
                              isEnabled: !startLoading,
                              isConfirmPassword: true,
                              hasLabel: true,
                              confirmPasswordLabel: 'Confirm new password',
                              confirmPasswordValidationLabel:
                                  'Confirm New Password',
                              matchWithController:
                                  cubit.newPasswordCubit.controller,
                              mismatchErrorText: 'The passwords do not match.',
                            ),
                          ),
                          SizedBox(height: 18.h),
                          StartSlideFadeAnimationComponent(
                            widgetIndexInAllAnimatedComponents: 6,
                            slideVertically: true,
                            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                                true,
                            performTheAnimation: cubit.performAnimation,
                            onAnimationCompleted: () =>
                                cubit.performAnimation = false,
                            child: SharedButton(
                              text: 'Update password',
                              icon: Icons.lock_reset_rounded,
                              isLoading: startLoading,
                              func: startLoading ? null : cubit.resetPassword,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'After changing your password, you will return to sign in.',
                      textAlign: TextAlign.center,
                      style: Theme.of(screenContext).textTheme.bodySmall
                          ?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
