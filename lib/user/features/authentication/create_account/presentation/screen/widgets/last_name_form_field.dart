import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class LastNameFormField extends StatelessWidget {
  const LastNameFormField({super.key});

  @override
  Widget build(BuildContext context) => CreateAccountWidgetBuilder(
    widgetIndexInAllAnimatedComponents: 3,
    slideVertically: false,
    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
        false,
    child: (startLoading) => NameFormField(
      cubit: context.read<CreateAccountCubit>().lastNameCubit,
      isEnabled: !startLoading,
      fieldLabel: 'Last name',
    ),
  );
}
