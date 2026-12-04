import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class PasswordFormFieldWidget extends StatelessWidget {
  const PasswordFormFieldWidget({super.key});

  @override
  Widget build(BuildContext context) => CreateAccountWidgetBuilder(
    widgetIndexInAllAnimatedComponents: 4,
    slideVertically: false,
    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
        false,
    child: (startLoading) => PasswordFormField(
      cubit: context.read<CreateAccountCubit>().passwordCubit,
      isEnabled: !startLoading,
      isConfirmPassword: false,
      hasLabel: true,
    ),
  );
}
