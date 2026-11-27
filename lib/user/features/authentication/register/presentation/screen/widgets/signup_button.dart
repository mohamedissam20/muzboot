import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/views/phone_form_field_with_verification_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import '../../../../check_email_and_send_verification/presentation/presentation.dart';
import 'email_phone_switcher.dart';

class SignupFieldAndButton extends StatelessWidget {
  const SignupFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<
      RegisterCubit,
      RegisterStates,
      ({bool startLoading, RegistrationIdentifier identifier})
    >(
      selector: (RegisterStates state) => (
        startLoading: state.startLoading,
        identifier: state.signUpIdentifier,
      ),
      builder: (buildContext, state) {
        return StartSlideFadeAnimationComponent(
          key: ValueKey('signup-fields-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 4,
          slideVertically: false,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.performTheAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: NameFormField(
                      cubit: cubit.firstNameCubit,
                      isEnabled: !state.startLoading,
                      fieldLabel: 'First name',
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: NameFormField(
                      cubit: cubit.lastNameCubit,
                      isEnabled: !state.startLoading,
                      fieldLabel: 'Last name',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              EmailPhoneSwitcher(
                selectedIdentifier: state.identifier,
                onChanged: cubit.selectSignUpIdentifier,
                semanticsLabel: 'Sign-up method',
                isEnabled: !state.startLoading,
              ),
              SizedBox(height: 10.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: state.identifier == RegistrationIdentifier.email
                    ? UniqueEmailFormFieldWithVerificationButton(
                        key: const ValueKey('signup-email-verification'),
                        cubit: cubit
                            .uniqueEmailFormFieldWithVerificationButtonCubit,
                        isEmailMustBeExists: false,
                        isStartLoadingPage: state.startLoading,
                      )
                    : PhoneFormFieldWithVerificationButton(
                        key: const ValueKey('signup-phone-verification'),
                        cubit: cubit
                            .signUpPhoneFormFieldWithVerificationButtonCubit,
                        startLoading: state.startLoading,
                      ),
              ),
              SizedBox(height: 10.h),
              PasswordFormField(
                cubit: cubit.signUpPasswordFormFieldCubit,
                isEnabled: !state.startLoading,
                isConfirmPassword: false,
                hasLabel: true,
              ),
            ],
          ),
        );
      },
    );
  }
}
