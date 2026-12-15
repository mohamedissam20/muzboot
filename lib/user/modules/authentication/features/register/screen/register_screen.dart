import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';
import 'package:shopping/user/modules/authentication/core/components/authentication_design.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/controller/verify_otp_states.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/screen/verify_otp_screen.dart';

import '../../../../../core/components/route_return_listener.dart';
import '../../../../../core/router/animations/live_animation_navigation_flags.dart';
import '../../../../../core/router/app_navigator_observer.dart';
import 'widgets/register_continue_as_guest_button.dart';
import 'widgets/register_create_account_form.dart';
import 'widgets/register_login_form.dart';
import 'widgets/register_toggle.dart';

class RegisterScreen extends StatelessWidget {
  final bool? guestMode;
  final String Function(AuthenticationUserEntity authenticationUserEntity) getAuthenticatedDestination;
  final String Function() getGuestDestination;
  final AppNavigatorObserver rootNavigatorObserver;

  const RegisterScreen({super.key, this.guestMode, required this.getAuthenticatedDestination, required this.getGuestDestination, required this.rootNavigatorObserver});

  @override
  Widget build(BuildContext navigationContext) {
    final bool isGuestMode = guestMode == true;
    final ColorScheme colors = Theme.of(navigationContext).colorScheme;
    final RegisterCubit cubit = navigationContext.read<RegisterCubit>();

    return RouteReturnListener(
      onRouteReturn: cubit.stopLoading,
      routeObserver: rootNavigatorObserver,
      child: BlocListener<RegisterCubit, RegisterStates>(
        listener: (BuildContext listenerContext, RegisterStates state) {
          if (state is NavigateToHomeScreen) {
            LiveAnimationNavigationFlagsManager.isLoggingInNowFromRegisterScreenOrLoggingOutToRegisterScreenOrToRememberMeScreenFlagToHelpMeInJoinUsSlideUpNavigationAnimation.prepareForStartingAnimation();
            RouteSessionResetManager.resetTo(
              getAuthenticatedDestination(state.authenticationUserEntity),
              extra: state.authenticationUserEntity,
            );
          } else if (state is NavigateGuestToHomeScreen) {
            LiveAnimationNavigationFlagsManager.isGoingToGuestModeFlagToHelpMeToGoToHomeLayoutAsNormalLoginWithoutAnyAdditionalAnimations.prepareForStartingAnimation();
            listenerContext.go(getGuestDestination());
          } else if (state is NavigateToEmailVerificationScreen) {
            listenerContext.push(
              RoutePaths.verifyOtpScreen,
              extra: VerifyOtpScreenParameters(
                email: state.email,
                flow: VerifyOtpFlow.signUp,
                registrationAttemptId: state.registrationAttemptId,
              ),
            );
          }
        },
        child: BlocSelector<RegisterCubit, RegisterStates, bool>(
          selector: (RegisterStates state) => state.isAnyActionLoading,
          builder: (BuildContext screenContext, bool isAnyActionLoading) {
            final RegisterCubit registerCubit = screenContext
                .read<RegisterCubit>();

            return BackScreen(
              showBackDialog: true,
              blockBackWhileLoading: isAnyActionLoading,
              child: Scaffold(
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  titleSpacing: 20.w,
                  title: StartSlideFadeAnimationComponent(
                    key: ValueKey(
                      'register-brand-${registerCubit.state.selectedIndex}',
                    ),
                    widgetIndexInAllAnimatedComponents: 1,
                    slideVertically: false,
                    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                    true,
                    performTheAnimation: registerCubit.performTheAnimation,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36.r,
                          height: 36.r,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.shopping_bag_rounded,
                            size: 20.r,
                            color: colors.primary,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Muzboot',
                          style: Theme.of(screenContext).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  actions: isGuestMode
                      ? [
                    IconButton(
                      tooltip: 'Close',
                      onPressed: isAnyActionLoading ? null : screenContext.pop,
                      icon: Icon(
                        Icons.close_rounded,
                        color: isAnyActionLoading
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                  ]
                      : null,
                ),
                body: AuthenticationPageContent(
                  padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 32.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: AuthenticationMotionBadge(
                          lottieName: 'signUpLottie',
                        ),
                      ),
                      SizedBox(height: 17.h),
                      Text(
                        'SHOPPING, MADE SIMPLE',
                        textAlign: TextAlign.center,
                        style: Theme.of(screenContext).textTheme.labelMedium
                            ?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.35,
                        ),
                      ),
                      SizedBox(height: 22.h),
                      BlocSelector<RegisterCubit, RegisterStates, int>(
                        selector: (RegisterStates state) => state.selectedIndex,
                        builder: (BuildContext introContext, int selectedIndex) {
                          final bool isSignIn =
                              selectedIndex == RegisterCubit.signInIndex;

                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.06),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: Column(
                              key: ValueKey(selectedIndex),
                              children: [
                                Text(
                                  isSignIn
                                      ? 'Welcome back'
                                      : 'Create your account',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(introContext)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: colors.onSurface),
                                ),
                                SizedBox(height: 7.h),
                                Text(
                                  isSignIn
                                      ? 'Sign in with your email and password.'
                                      : 'Create an account with your email and password.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(introContext)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                      const RegisterToggle(),
                      SizedBox(height: 16.h),
                      AuthenticationPanel(
                        padding: EdgeInsets.all(20.r),
                        child: BlocSelector<RegisterCubit, RegisterStates, int>(
                          selector: (RegisterStates state) => state.selectedIndex,
                          builder:
                              (
                              BuildContext formsContext,
                              int selectedIndex,
                              ) => AnimatedSize(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.topCenter,
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Offstage(
                                  offstage:
                                  selectedIndex !=
                                      RegisterCubit.signInIndex,
                                  child: TickerMode(
                                    enabled:
                                    selectedIndex ==
                                        RegisterCubit.signInIndex,
                                    child: const RegisterLoginForm(),
                                  ),
                                ),
                                Offstage(
                                  offstage:
                                  selectedIndex !=
                                      RegisterCubit.signUpIndex,
                                  child: TickerMode(
                                    enabled:
                                    selectedIndex ==
                                        RegisterCubit.signUpIndex,
                                    child: Column(
                                      children: [
                                        RegisterCreateAccountForm(
                                          hasContinueAsGuestButton:
                                          !isGuestMode,
                                        ),
                                        if (!isGuestMode)
                                          const RegisterContinueAsGuestButton(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
