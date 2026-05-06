import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/views/phone_form_field_with_verification_button.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';

class PhoneFormFieldAndVerifyButton extends StatelessWidget {
  const PhoneFormFieldAndVerifyButton({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit createAccountCubit = context.read<CreateAccountCubit>();
    return BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
      selector: (state) => state.isValidPhone,
      builder: (context, isValidPhone) {
        return ShakeWidget(
          shake: createAccountCubit.phoneShake,
          child: CreateAccountWidgetBuilder(
            widgetIndexInAllAnimatedComponents: 6,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                false,
            child: (startLoading) => Container(
              decoration: BoxDecoration(
                border: !isValidPhone
                    ? Border.all(color: Colors.red, width: 1)
                    : null,
              ),
              child: PhoneFormFieldWithVerificationButton(
                cubit: createAccountCubit.phoneFormFieldWithVerificationButtonCubit,
                    startLoading: startLoading,
              ),
            ),
          ),
        );
      },
    );
  }
}
