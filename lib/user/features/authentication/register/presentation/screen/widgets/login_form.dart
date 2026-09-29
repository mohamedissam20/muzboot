import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../core/router/routes.dart';
import '../../../../../../core/text_form_fields/email/email_form_field.dart';
import '../../../../../../core/text_form_fields/password/password_form_field.dart';
import '../../../../../../core/utils/color_manager.dart';
import '../../../../../../core/utils/text_styles.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    Widget itemBuilder({
      required Widget child,
      required bool
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    }) {
      return StartSlideFadeAnimationComponent(
        widgetIndexInAllAnimatedComponents: 5,
        slideVertically: false,
        startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
            startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
        performTheAnimation: cubit.performTheAnimation,
        child: child,
      );
    }

    Widget separatorBuilder() => SizedBox(height: 8.h);
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (_, bool startLoading) {
        return Column(
          children: [
            itemBuilder(
              child: EmailFormField(
                cubit: cubit.emailFormFieldCubit,
                isEnabled: !startLoading,
                labelText: "Email",
              ),
              startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                  true,
            ),
            separatorBuilder(),
            itemBuilder(
              child: PasswordFormField(
                cubit: cubit.passwordFormFieldCubit,
                isEnabled: !startLoading,
                isConfirmPassword: false,
                hasLabel: true,
              ),
              startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                  false,
            ),
            separatorBuilder(),
            itemBuilder(
              child: const RemindMeAndForgetPassword(),
              startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                  true,
            ),
          ],
        );
      },
    );
  }
}

class RemindMeAndForgetPassword extends StatelessWidget {
  const RemindMeAndForgetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [const RemindMe(), const ForgetPassword()],
    );
  }
}

class RemindMe extends StatelessWidget {
  const RemindMe({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return Row(
      children: [
        BlocSelector<
          RegisterCubit,
          RegisterStates,
          (bool remindMe, bool startLoading)
        >(
          selector: (state) => (state.remindMe, state.startLoading),
          builder:
              (
                BuildContext theContext,
                (bool remindMe, bool startLoading) remindMeModel,
              ) {
                final bool remindMe = remindMeModel.$1;
                final bool startLoading = remindMeModel.$2;
                return SizedBox(
                  height: 20.r,
                  width: 20.r,
                  child: Checkbox(
                    value: remindMe,
                    activeColor: Colors.blue,
                    onChanged: startLoading
                        ? null
                        : (value) {
                            cubit.remindMeLater(value);
                          },
                  ),
                );
              },
        ),
        SizedBox(width: 5.w),
        Text("Remember Me", style: TextStyles.font15Regular(context: context)),
      ],
    );
  }
}

class ForgetPassword extends StatelessWidget {
  const ForgetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (_, startLoading) {
        return GestureDetector(
          onTap: startLoading
              ? null
              : () {
                  context.push(Routes.forgetPasswordScreen);
                },
          child: Text(
            "Forgot Password ?",
            style: TextStyles.font15Regular(context: context).copyWith(
              color: startLoading
                  ? ColorManager.grey(context: context)
                  : ColorManager.appMainColor(context: context),
            ),
          ),
        );
      },
    );
  }
}
