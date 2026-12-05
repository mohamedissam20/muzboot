import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import '../../../../../../core/components/shared_button.dart';

class LoginButton extends StatelessWidget {
  const LoginButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (buildContext, bool startLoading) {
        return StartSlideFadeAnimationComponent(
          key: ValueKey('signin-button-${cubit.state.selectedIndex}'),
          widgetIndexInAllAnimatedComponents: 5,
          slideVertically: true,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.shouldAnimateSignIn,
          isLastComponent: (bool shouldKeepAnimating) =>
          cubit.shouldAnimateSignIn = shouldKeepAnimating,
          child: SharedButton(
            text: 'Sign in',
            icon: Icons.arrow_forward_rounded,
            func: startLoading ? null : cubit.login,
          ),
        );
      },
    );
  }
}
