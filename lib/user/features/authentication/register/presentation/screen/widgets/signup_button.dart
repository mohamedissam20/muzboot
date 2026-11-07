import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import '../../../../check_email_and_send_verification/presentation/email_form_field_with_verification_button/views/email_form_field_with_verification_button.dart';

class SignupFieldAndButton extends StatelessWidget {
  const SignupFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (_, bool startLoading) {
        return StartSlideFadeAnimationComponent(
          key: ValueKey('signup-email-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 5,
          slideVertically: false,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.performTheAnimation,
          child: EmailFormFieldWithVerificationButton(
            cubit: cubit.emailFormFieldWithVerificationButtonCubit,
            isEmailMustBeExists: false,
            isStartLoadingPage: startLoading,
          ),
        );
      },
    );
  }
}
