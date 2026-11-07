import 'package:flutter/material.dart' hide Title;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/cancel_button_if_guest_mode.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_and_signup_tap_bar.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/sign_in_view.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/sign_up_view.dart';

class RegisterScreen extends StatelessWidget {
  final bool? guestMode;

  const RegisterScreen({super.key, this.guestMode});

  @override
  Widget build(BuildContext navigationContext) {
    final bool isGuestMode = guestMode != null;
    final colors = Theme.of(navigationContext).colorScheme;

    return BlocListener<RegisterCubit, RegisterStates>(
      listener: (BuildContext listenerContext, RegisterStates state) {
        if (state is NavigateToHomeScreen) {
          Routes.resetTo(
            Routes.homeScreen,
            comingFrom: Routes.registerScreen,
            extra: state.userDataEntity,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 20.w,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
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
                style: Theme.of(navigationContext).textTheme.titleLarge,
              ),
            ],
          ),
          actions: cancelButtonIfGuestMode(
            isGuestMode: isGuestMode,
            navigationContext: navigationContext,
          ),
        ),
        body: AuthenticationBackdrop(
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 32.h),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth > 540
                          ? 500
                          : constraints.maxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: AuthenticationMotionBadge(
                            lottieName: 'signUpLottie',
                          ),
                        ),
                        SizedBox(height: 17.h),
                        Text(
                          'SHOPPING, MADE SIMPLE',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.35,
                              ),
                        ),
                        SizedBox(height: 23.h),
                        BlocSelector<RegisterCubit, RegisterStates, int>(
                          selector: (state) => state.selectedIndex,
                          builder: (context, selectedIndex) {
                            final isLogin = selectedIndex == 0;
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) =>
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
                              child: AuthenticationIntro(
                                key: ValueKey(selectedIndex),
                                title: isLogin
                                    ? 'Welcome back'
                                    : 'Create your account',
                                subtitle: isLogin
                                    ? 'Sign in and get back to the things you love.'
                                    : 'Start with your email. It only takes a minute.',
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                        const LoginAndSignupTapBar(),
                        SizedBox(height: 16.h),
                        AuthenticationPanel(
                          padding: EdgeInsets.all(20.r),
                          child:
                              BlocSelector<RegisterCubit, RegisterStates, int>(
                                selector: (state) => state.selectedIndex,
                                builder: (context, selectedIndex) =>
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 260,
                                      ),
                                      curve: Curves.easeInOutCubic,
                                      alignment: Alignment.topCenter,
                                      child: Stack(
                                        alignment: Alignment.topCenter,
                                        children: [
                                          Offstage(
                                            offstage: selectedIndex != 0,
                                            child: TickerMode(
                                              enabled: selectedIndex == 0,
                                              child: const SignInView(),
                                            ),
                                          ),
                                          Offstage(
                                            offstage: selectedIndex != 1,
                                            child: TickerMode(
                                              enabled: selectedIndex == 1,
                                              child: SignUpView(
                                                isGuestMode: isGuestMode,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
