import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/alternative_auth_buttons.dart';

import '../phone_auth_screen.dart';
import 'login_button.dart';
import 'login_form.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();

    return Column(
      children: [
        const LoginForm(),
        SizedBox(height: 18.h),
        BlocSelector<RegisterCubit, RegisterStates, bool>(
          selector: (RegisterStates state) => state.startLoading,
          builder: (buildContext, bool startLoading) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: startLoading
                  ? SizedBox(
                      key: const ValueKey('loading'),
                      height: 54.h,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : const SizedBox(
                      key: ValueKey('button'),
                      child: LoginButton(),
                    ),
            );
          },
        ),
        SizedBox(height: 20.h),
        StartSlideFadeAnimationComponent(
          key: ValueKey('signin-phone-option-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 6,
          slideVertically: true,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.shouldAnimateSignIn,
          isLastComponent: (bool shouldKeepAnimating) =>
              cubit.shouldAnimateSignIn = shouldKeepAnimating,
          child: BlocSelector<RegisterCubit, RegisterStates, bool>(
            selector: (RegisterStates state) => state.startLoading,
            builder: (BuildContext context, bool startLoading) {
              return AlternativeAuthButtons(
                actionLabel: 'SIGN IN',
                onPhonePressed: startLoading
                    ? null
                    : () {
                        context.push<String>(
                          Routes.phoneAuthScreen,
                          extra: PhoneAuthMode.signIn,
                        );
                      },
              );
            },
          ),
        ),
      ],
    );
  }
}
