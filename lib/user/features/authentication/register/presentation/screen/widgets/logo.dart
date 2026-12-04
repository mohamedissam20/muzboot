import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';

import '../../../../widgets.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return StartSlideFadeAnimationComponent(
      widgetIndexInAllAnimatedComponents: 2,
      slideVertically: false,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          false,
      performTheAnimation: cubit.performTheAnimation,
      child: AuthenticationWidgets.logo(lottieName: 'signUpLottie'),
    );
  }
}
