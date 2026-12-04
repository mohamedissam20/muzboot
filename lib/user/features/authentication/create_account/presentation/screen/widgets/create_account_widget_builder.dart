import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';

class CreateAccountWidgetBuilder extends StatelessWidget {
  final int widgetIndexInAllAnimatedComponents;
  final bool slideVertically;
  final bool
  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically;
  final Widget Function(bool startLoading) child;
  const CreateAccountWidgetBuilder({
    super.key,
    required this.widgetIndexInAllAnimatedComponents,
    required this.slideVertically,
    required this.startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    required this.child,
  });

  Widget widgetBuilder({
    required bool performTheAnimation,
    required Widget child,
  }) {
    return StartSlideFadeAnimationComponent(
      widgetIndexInAllAnimatedComponents: widgetIndexInAllAnimatedComponents,
      slideVertically: slideVertically,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
      performTheAnimation: performTheAnimation,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
      selector: (state) => state.startLoading,
      builder: (BuildContext cubitContext, bool startLoading) {
        return widgetBuilder(
          performTheAnimation: cubit.performAnimation,
          child: child(startLoading),
        );
      },
    );
  }
}
