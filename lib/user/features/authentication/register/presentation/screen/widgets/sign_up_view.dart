import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/phone_auth_screen.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/alternative_auth_buttons.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/signup_button.dart';

import '../../../../../../core/components/start_slide_fade_animation_component.dart';
import 'continue_as_guest_button.dart';

class SignUpView extends StatelessWidget {
  final bool isGuestMode;

  const SignUpView({super.key, required this.isGuestMode});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SignupFieldAndButton(),
        SizedBox(height: 20.h),
        StartSlideFadeAnimationComponent(
          key: ValueKey('signup-social-options-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 5,
          slideVertically: true,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.shouldAnimateSignUp,
          isLastComponent: (bool shouldKeepAnimating) =>
              cubit.shouldAnimateSignUp = shouldKeepAnimating,
          child: Column(
            children: [
              AlternativeAuthButtons(
                actionLabel: 'SIGN UP',
                onPhonePressed: () {
                  context.push<String>(
                    Routes.phoneAuthScreen,
                    extra: PhoneAuthMode.signUp,
                  );
                },
              ),
              if (!isGuestMode) ...[
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(child: Divider(color: colors.outlineVariant)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        'OR',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: colors.outlineVariant)),
                  ],
                ),
                SizedBox(height: 16.h),
                const ContinueAsGuestButton(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
