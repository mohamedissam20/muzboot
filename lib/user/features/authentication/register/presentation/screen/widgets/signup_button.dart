import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import '../../../../check_email_and_send_verification/presentation/presentation.dart';

class SignupFieldAndButton extends StatelessWidget {
  const SignupFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (buildContext, bool startLoading) {
        return StartSlideFadeAnimationComponent(
          key: ValueKey('signup-email-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 4,
          slideVertically: false,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.performTheAnimation,
          child: UniqueEmailFormFieldWithVerificationButton(
            cubit: cubit.uniqueEmailFormFieldWithVerificationButtonCubit,
            isEmailMustBeExists: false,
            isStartLoadingPage: startLoading,
          ),
        );
      },
    );
  }
}
