import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/core/components/authentication_visual_components.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_states.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_states.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/screen/verify_otp_screen.dart';

import 'widgets/forget_password_email_form.dart';

class ForgetPasswordScreen extends StatelessWidget {
  final AppNavigatorObserver? rootNavigatorObserver;

  const ForgetPasswordScreen({
    super.key,
    this.rootNavigatorObserver,
  });

  @override
  Widget build(BuildContext context) {
    final ForgetPasswordCubit cubit = context.read<ForgetPasswordCubit>();

    final Widget screen = BlocListener<ForgetPasswordCubit, ForgetPasswordStates>(
      listener: (BuildContext listenerContext, ForgetPasswordStates state) {
        if (state is NavigateToRecoveryOtpScreen) {
          listenerContext.push(
            AuthenticationRoutePaths.verifyOtpScreen,
            extra: VerifyOtpScreenParameters(
              email: state.email,
              flow: VerifyOtpFlow.passwordRecovery,
            ),
          );
        }
      },
      child: BlocSelector<ForgetPasswordCubit, ForgetPasswordStates, bool>(
        selector: (ForgetPasswordStates state) => state.startLoading,
        builder: (BuildContext screenContext, bool startLoading) {
          final ForgetPasswordCubit cubit = screenContext.read<ForgetPasswordCubit>();
          final ColorScheme colors = Theme.of(screenContext).colorScheme;

          return ValueListenableBuilder<TextEditingValue>(
            valueListenable: cubit.emailCubit.controller,
            builder: (BuildContext valueContext, TextEditingValue emailValue, Widget? child) {
              final bool isEmailNotEmpty = emailValue.text.trim().isNotEmpty;

              return BackScreen(
                showBackDialog: isEmailNotEmpty,
                blockBackWhileLoading: startLoading,
                child: child!,
              );
            },
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                titleSpacing: 12.w,
                leading: IconButton(
                  tooltip: 'Go back',
                  onPressed: startLoading ? null : () => handleBack(showBackDialog: cubit.emailCubit.controller.text.trim().isNotEmpty, navigationContext: screenContext),
                  icon: Icon(Icons.arrow_back_rounded, color: startLoading ? colors.onSurfaceVariant : colors.onSurface),
                ),
                title: StartSlideFadeAnimationComponent(
                  widgetIndexInAllAnimatedComponents: 1,
                  slideVertically: false,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
                  child: Text('Forgot password', style: Theme.of(screenContext).textTheme.titleLarge),
                ),
              ),
              body: AuthenticationPageContent(
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 30.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (startLoading) ...[ClipRRect(borderRadius: BorderRadius.circular(99.r), child: const LinearProgressIndicator(minHeight: 3)), SizedBox(height: 14.h)],
                    StartSlideFadeAnimationComponent(
                      widgetIndexInAllAnimatedComponents: 2,
                      slideVertically: false,
                      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: false,
                      child: const Center(child: AuthenticationMotionBadge(lottieName: 'forgetPasswordLottie')),
                    ),
                    SizedBox(height: 24.h),
                    StartSlideFadeAnimationComponent(
                      widgetIndexInAllAnimatedComponents: 3,
                      slideVertically: false,
                      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
                      child: Column(
                        children: [
                          Text(
                            'ACCOUNT RECOVERY',
                            textAlign: TextAlign.center,
                            style: Theme.of(screenContext).textTheme.labelMedium?.copyWith(color: colors.primary, fontWeight: FontWeight.w800, letterSpacing: 1.25),
                          ),
                          SizedBox(height: 9.h),
                          const AuthenticationIntro(title: 'Forgot your password?', subtitle: 'Enter the email address linked to your account to continue.', textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    AuthenticationPanel(padding: EdgeInsets.all(20.r), child: const ForgetPasswordEmailForm()),
                    SizedBox(height: 12.h),
                    StartSlideFadeAnimationComponent(
                      widgetIndexInAllAnimatedComponents: 6,
                      slideVertically: true,
                      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
                      child: TextButton.icon(
                        onPressed: startLoading ? null : () => handleBack(showBackDialog: cubit.emailCubit.controller.text.trim().isNotEmpty, navigationContext: screenContext),
                        icon: Icon(Icons.arrow_back_rounded, size: 18.r),
                        label: const Text('Back to sign in'),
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

    final AppNavigatorObserver? routeObserver = rootNavigatorObserver;
    if (routeObserver == null) return screen;

    return RouteReturnListener(
      routeObserver: routeObserver,
      onRouteReturn: cubit.stopLoading,
      child: screen,
    );
  }
}
