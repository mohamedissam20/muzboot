import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class NextButton extends StatelessWidget {
  final String email;
  const NextButton({super.key, required this.email});

  @override
  Widget build(BuildContext context) => CreateAccountWidgetBuilder(
    widgetIndexInAllAnimatedComponents: 10,
    slideVertically: true,
    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
        true,
    child: (startLoading) => SharedButton(
      text: "Next",
      func: startLoading
          ? null
          : () {
              context.read<CreateAccountCubit>().nextButton(email: email);
            },
    ),
  );
}
