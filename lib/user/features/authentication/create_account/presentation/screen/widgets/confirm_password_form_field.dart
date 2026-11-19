import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class ConfirmPasswordFormField extends StatelessWidget {
  const ConfirmPasswordFormField({super.key});

  @override
  Widget build(BuildContext context) => CreateAccountWidgetBuilder(
    widgetIndexInAllAnimatedComponents: 5,
    slideVertically: false,
    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
        true,
    child: (startLoading) => PasswordFormField(
      cubit: context.read<CreateAccountCubit>().confirmPasswordCubit,
      isEnabled: !startLoading,
      isConfirmPassword: true,
      matchWithController: context.read<CreateAccountCubit>().passwordCubit.controller,
      hasLabel: true,
    ),
  );
}
