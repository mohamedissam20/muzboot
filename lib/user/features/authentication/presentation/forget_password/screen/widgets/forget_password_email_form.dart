import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/features/authentication/presentation/forget_password/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/forget_password/controller/forget_password_states.dart';

class ForgetPasswordEmailForm extends StatelessWidget {
  const ForgetPasswordEmailForm({super.key});

  @override
  Widget build(BuildContext context) {
    final ForgetPasswordCubit forgetPasswordCubit = context
        .read<ForgetPasswordCubit>();

    return BlocSelector<ForgetPasswordCubit, ForgetPasswordStates, bool>(
      selector: (ForgetPasswordStates state) => state.startLoading,
      builder: (BuildContext context, bool startLoading) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 4,
            slideVertically: false,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: forgetPasswordCubit.performAnimation,
            child: EmailFormField(
              cubit: forgetPasswordCubit.emailCubit,
              isEnabled: !startLoading,
              hintText: 'Enter your email address',
              labelText: 'Email address',
            ),
          ),
          SizedBox(height: 18.h),
          StartSlideFadeAnimationComponent(
            widgetIndexInAllAnimatedComponents: 5,
            slideVertically: true,
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                true,
            performTheAnimation: forgetPasswordCubit.performAnimation,
            child: SharedButton(
              text: 'Send recovery code',
              func: startLoading
                  ? null
                  : () => forgetPasswordCubit.sendRecoveryCode(),
              icon: Icons.mark_email_read_outlined,
              isLoading: startLoading,
            ),
          ),
        ],
      ),
    );
  }
}
