import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_states.dart';

class RegisterCreateAccountForm extends StatelessWidget {
  final bool hasContinueAsGuestButton;

  const RegisterCreateAccountForm({
    super.key,
    required this.hasContinueAsGuestButton,
  });

  @override
  Widget build(BuildContext context) {
    final RegisterCubit registerCubit = context.read<RegisterCubit>();

    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (BuildContext formContext, bool startLoading) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StartSlideFadeAnimationComponent(
            key: ValueKey(
              'register-sign-up-email-${registerCubit.state.selectedIndex}',
            ),
            widgetIndexInAllAnimatedComponents: 4,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: registerCubit.shouldAnimateSignUp,
            child: EmailFormField(
              cubit: registerCubit.signUpEmailCubit,
              isEnabled: !startLoading,
              labelText: 'Email',
              hintText: 'Enter your email address',
            ),
          ),
          SizedBox(height: 10.h),
          StartSlideFadeAnimationComponent(
            key: ValueKey(
              'register-sign-up-password-${registerCubit.state.selectedIndex}',
            ),
            widgetIndexInAllAnimatedComponents: 5,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                false,
            performTheAnimation: registerCubit.shouldAnimateSignUp,
            child: PasswordFormField(
              cubit: registerCubit.signUpPasswordCubit,
              isEnabled: !startLoading,
              isConfirmPassword: false,
              hasLabel: true,
            ),
          ),
          SizedBox(height: 10.h),
          StartSlideFadeAnimationComponent(
            key: ValueKey(
              'register-sign-up-confirm-password-${registerCubit.state.selectedIndex}',
            ),
            widgetIndexInAllAnimatedComponents: 6,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: registerCubit.shouldAnimateSignUp,
            child: PasswordFormField(
              cubit: registerCubit.confirmPasswordCubit,
              isEnabled: !startLoading,
              isConfirmPassword: true,
              hasLabel: true,
              matchWithController: registerCubit.signUpPasswordCubit.controller,
              mismatchErrorText: 'Passwords do not match.',
            ),
          ),
          SizedBox(height: 12.h),
          StartSlideFadeAnimationComponent(
            key: ValueKey(
              'register-verification-note-${registerCubit.state.selectedIndex}',
            ),
            widgetIndexInAllAnimatedComponents: 7,
            slideVertically: true,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: registerCubit.shouldAnimateSignUp,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 17.r,
                  color: Theme.of(formContext).colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'We’ll send a verification code to this email next. Once you verify it, your account will be ready and you can sign in with the email and password you entered here.',
                    style: Theme.of(formContext).textTheme.bodySmall?.copyWith(
                      color: Theme.of(formContext).colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          StartSlideFadeAnimationComponent(
            key: ValueKey(
              'register-create-account-button-${registerCubit.state.selectedIndex}',
            ),
            widgetIndexInAllAnimatedComponents: 8,
            slideVertically: true,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: registerCubit.shouldAnimateSignUp,
            isLastComponent: hasContinueAsGuestButton
                ? null
                : (bool shouldKeepAnimating) =>
                      registerCubit.shouldAnimateSignUp = shouldKeepAnimating,
            child: SharedButton(
              text: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              isLoading: startLoading,
              func: startLoading ? null : registerCubit.signUp,
            ),
          ),
        ],
      ),
    );
  }
}
