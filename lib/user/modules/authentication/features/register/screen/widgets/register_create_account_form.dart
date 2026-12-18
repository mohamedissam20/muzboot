import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';

class RegisterCreateAccountForm extends StatelessWidget {
  final bool hasContinueAsGuestButton;

  const RegisterCreateAccountForm({
    super.key,
    required this.hasContinueAsGuestButton,
  });

  @override
  Widget build(BuildContext context) {
    final RegisterCubit registerCubit = context.read<RegisterCubit>();

    return BlocSelector<
      RegisterCubit,
      RegisterStates,
      ({bool isCreatingAccount, bool isAnyActionLoading})
    >(
      selector: (RegisterStates state) => (
        isCreatingAccount: state.isCreatingAccount,
        isAnyActionLoading: state.isAnyActionLoading,
      ),
      builder: (
        BuildContext formContext,
        ({bool isCreatingAccount, bool isAnyActionLoading}) state,
      ) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 4,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            child: EmailFormField(
              cubit: registerCubit.signUpEmailCubit,
              isEnabled: !state.isAnyActionLoading,
              nextFocusNode: registerCubit.signUpPasswordCubit.focusNode,
              labelText: 'Email',
              hintText: 'Enter your email address',
            ),
          ),
          SizedBox(height: 10.h),
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 5,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                false,
            child: PasswordFormField(
              cubit: registerCubit.signUpPasswordCubit,
              isEnabled: !state.isAnyActionLoading,
              isConfirmPassword: false,
              hasLabel: true,
              nextFocusNode: registerCubit.confirmPasswordCubit.focusNode,
              onValueChanged: registerCubit.onSignUpPasswordChanged,
            ),
          ),
          SizedBox(height: 10.h),
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 6,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            child: PasswordFormField(
              cubit: registerCubit.confirmPasswordCubit,
              isEnabled: !state.isAnyActionLoading,
              isConfirmPassword: true,
              hasLabel: true,
              textInputAction: TextInputAction.done,
              onSubmitted: () => registerCubit.signUp(),
              matchWithController: registerCubit.signUpPasswordCubit.controller,
              mismatchErrorText: 'Passwords do not match.',
            ),
          ),
          SizedBox(height: 12.h),
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 7,
            slideVertically: true,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 17.r,
                  color: Theme.of(formContext).colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'If this email is already registered and verified, we won’t send a sign-up code. If you don’t receive one, try signing in or use Forgot password.',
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
            widgetIndexInAllAnimatedComponents: 8,
            slideVertically: true,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            child: SharedButton(
              text: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              isLoading: state.isCreatingAccount,
              func: state.isAnyActionLoading ? null : registerCubit.signUp,
            ),
          ),
        ],
      ),
    );
  }
}
