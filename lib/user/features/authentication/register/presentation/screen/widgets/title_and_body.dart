import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

class TitleAndBody extends StatelessWidget {
  final String titleText;
  final String bodyText;

  const TitleAndBody({
    super.key,
    required this.titleText,
    required this.bodyText,
  });

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();

    Widget buildTitleAndBody({required Widget child}) {
      return StartSlideFadeAnimationComponent(
        widgetIndexInAllAnimatedComponents: 3,
        slideVertically: false,
        startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
            true,
        performTheAnimation: cubit.performTheAnimation,
        child: child,
      );
    }

    return Column(
      children: [
        buildTitleAndBody(
          child: AuthenticationWidgets.title(context: context, text: titleText),
        ),
        buildTitleAndBody(
          child: AuthenticationWidgets.body(context: context, text: bodyText),
        ),
      ],
    );
  }
}
