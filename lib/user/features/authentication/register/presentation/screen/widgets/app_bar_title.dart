import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';

import '../../controller/register_states.dart';

class AppBarTitle extends StatelessWidget {
  const AppBarTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<RegisterCubit, RegisterStates, int>(
      selector: (RegisterStates state) => state.selectedIndex,
      builder: (BuildContext appBarContext, int selectedIndex) {
        return StartSlideFadeAnimationComponent(
          widgetIndexInAllAnimatedComponents: 1,
          slideVertically: false,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: cubit.performTheAnimation,
          child: Text(selectedIndex == 0 ? "Login" : "Sign Up"),
        );
      },
    );
  }
}
