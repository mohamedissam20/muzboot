import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import '../../../../../../core/text_form_fields/email/email_form_field.dart';
import '../../../../../../core/text_form_fields/password/password_form_field.dart';
import '../../../../../../core/text_form_fields/unique_phone_form_field/unique_phone_form_field.dart';
import 'email_phone_switcher.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    Widget itemBuilder({
      required String animationKey,
      required Widget child,
      required bool
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically,
    }) {
      return StartSlideFadeAnimationComponent(
        key: ValueKey('$animationKey-${cubit.state.selectedIndex}'),
        widgetIndexInAllAnimatedComponents: 4,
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
      builder: (buildContext, bool startLoading) {
        return Column(
          children: [
            itemBuilder(
              animationKey: 'signin-identifier-switcher',
              child:
                  BlocSelector<
                    RegisterCubit,
                    RegisterStates,
                    RegistrationIdentifier
                  >(
                    selector: (RegisterStates state) => state.loginIdentifier,
                    builder:
                        (context, RegistrationIdentifier selectedIdentifier) {
                          return EmailPhoneSwitcher(
                            selectedIdentifier: selectedIdentifier,
                            onChanged: cubit.selectLoginIdentifier,
                            semanticsLabel: 'Sign-in method',
                            isEnabled: !startLoading,
                          );
                        },
                  ),
              startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                  true,
            ),
            separatorBuilder(),
            BlocSelector<RegisterCubit, RegisterStates, RegistrationIdentifier>(
              selector: (RegisterStates state) => state.loginIdentifier,
              builder: (context, RegistrationIdentifier selectedIdentifier) {
                if (selectedIdentifier == RegistrationIdentifier.email) {
                  return itemBuilder(
                    animationKey: 'signin-email',
                    child: EmailFormField(
                      cubit: cubit.uniqueEmailFormFieldCubit,
                      isEnabled: !startLoading,
                      labelText: 'Email',
                    ),
                    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                        true,
                  );
                }

                return itemBuilder(
                  animationKey: 'signin-phone',
                  child: UniquePhoneFormField(
                    cubit: cubit
                        .phoneFormFieldWithVerificationButtonCubit
                        .uniquePhoneFormFieldCubit,
                    isEnabled: !startLoading,
                    isPhoneMustBeUnique: false,
                    labelText: 'Phone number',
                  ),
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      true,
                );
              },
            ),
            separatorBuilder(),
            itemBuilder(
              animationKey: 'signin-password',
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
              animationKey: 'signin-options',
              child: const RememberMeAndForgetPassword(),
              startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                  true,
            ),
          ],
        );
      },
    );
  }
}

class RememberMeAndForgetPassword extends StatelessWidget {
  const RememberMeAndForgetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [const RememberMe(), const ForgetPassword()],
    );
  }
}

class RememberMe extends StatelessWidget {
  const RememberMe({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return Row(
      children: [
        BlocSelector<
          RegisterCubit,
          RegisterStates,
          (bool rememberMe, bool startLoading)
        >(
          selector: (state) => (state.rememberMe, state.startLoading),
          builder:
              (
                BuildContext theContext,
                (bool rememberMe, bool startLoading) rememberMeModel,
              ) {
                final bool rememberMe = rememberMeModel.$1;
                final bool startLoading = rememberMeModel.$2;
                return SizedBox(
                  height: 24.r,
                  width: 24.r,
                  child: Checkbox(
                    value: rememberMe,
                    onChanged: startLoading
                        ? null
                        : (value) {
                            cubit.setRememberMe(value);
                          },
                  ),
                );
              },
        ),
        SizedBox(width: 7.w),
        Text(
          'Remember me',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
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
      builder: (buildContext, startLoading) {
        return TextButton(
          onPressed: startLoading
              ? null
              : () => context.push(Routes.forgetPasswordScreen),
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Forgot password?'),
        );
      },
    );
  }
}
