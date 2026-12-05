import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/core/text_form_fields/unique_email_form_field/unique_email_form_field.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class SignupFieldAndButton extends StatelessWidget {
  const SignupFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();

    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (BuildContext context, bool startLoading) {
        return StartSlideFadeAnimationComponent(
          key: ValueKey('signup-fields-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 1,
          slideVertically: false,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
          performTheAnimation: cubit.shouldAnimateSignUp,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UniqueEmailFormField(key: const ValueKey('signup-email'), cubit: cubit.uniqueEmailFormFieldWithVerificationButtonCubit.uniqueEmailFormFieldCubit, isEnabled: !startLoading, isEmailMustBeExists: false),
              SizedBox(height: 10.h),
              PasswordFormField(
                cubit: cubit.signUpPasswordFormFieldCubit,
                isEnabled: !startLoading,
                isConfirmPassword: false,
                hasLabel: true,
              ),
              SizedBox(height: 10.h),
              PasswordFormField(
                key: const ValueKey('signup-confirm-password'),
                cubit: cubit.confirmSignUpPasswordFormFieldCubit,
                isEnabled: !startLoading,
                isConfirmPassword: true,
                hasLabel: true,
                matchWithController:
                    cubit.signUpPasswordFormFieldCubit.controller,
                mismatchErrorText: 'Passwords do not match.',
              ),
              SizedBox(height: 10.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined, size: 16.r, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 7.w),
                  Expanded(
                    child: Text(
                      'We’ll send a verification code to this email next. Once you verify it, your account will be ready and you can sign in with the email and password you entered here.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              const SharedButton(text: 'Create account', icon: Icons.person_add_alt_1_rounded, func: null),
            ],
          ),
        );
      },
    );
  }
}
