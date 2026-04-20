import 'package:flutter/material.dart';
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
    return BlocSelector<RegisterCubit,RegisterStates,bool>(
      selector: (RegisterStates state)=> state.startLoading,
      builder: (_, bool startLoading) {
        return StartSlideFadeAnimationComponent(
          widgetIndexInAllAnimatedComponents: 6,
          slideVertically: true,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
          performTheAnimation: cubit.performTheAnimation,
          isLastComponent: (bool newPerformTheAnimationValue)=> cubit.performTheAnimation = newPerformTheAnimationValue,
          child: SharedButton(text: "Login", func: startLoading ? null : cubit.login),
        );
      }
    );
  }
}
