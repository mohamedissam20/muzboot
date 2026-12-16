import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';

class RegisterLoginForm extends StatelessWidget {
  const RegisterLoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit registerCubit = context.read<RegisterCubit>();

    return BlocSelector<
      RegisterCubit,
      RegisterStates,
      ({
        bool isSigningIn,
        bool isAnyActionLoading,
        bool rememberMe,
        int selectedIndex,
        bool shouldAnimateLogin,
      })
    >(
      selector: (RegisterStates state) => (
        isSigningIn: state.isSigningIn,
        isAnyActionLoading: state.isAnyActionLoading,
        rememberMe: state.rememberMe,
        selectedIndex: state.selectedIndex,
        shouldAnimateLogin: state.shouldAnimateLogin,
      ),
      builder:
          (
            BuildContext formContext,
            ({
              bool isSigningIn,
              bool isAnyActionLoading,
              bool rememberMe,
              int selectedIndex,
              bool shouldAnimateLogin,
            })
            formState,
          ) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StartSlideFadeAnimationComponent(
                  key: ValueKey(
                    'register-login-email-${formState.selectedIndex}',
                  ),
                  widgetIndexInAllAnimatedComponents: 4,
                  slideVertically: false,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      true,
                  performTheAnimation: formState.shouldAnimateLogin,
                  child: EmailFormField(
                    cubit: registerCubit.emailCubit,
                    isEnabled: !formState.isAnyActionLoading,
                    labelText: 'Email',
                    hintText: 'Enter your email address',
                  ),
                ),
                SizedBox(height: 10.h),
                StartSlideFadeAnimationComponent(
                  key: ValueKey(
                    'register-login-password-${formState.selectedIndex}',
                  ),
                  widgetIndexInAllAnimatedComponents: 5,
                  slideVertically: false,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      false,
                  performTheAnimation: formState.shouldAnimateLogin,
                  child: PasswordFormField(
                    cubit: registerCubit.passwordCubit,
                    isEnabled: !formState.isAnyActionLoading,
                    isConfirmPassword: false,
                    hasLabel: true,
                  ),
                ),
                SizedBox(height: 8.h),
                StartSlideFadeAnimationComponent(
                  key: ValueKey(
                    'register-login-options-${formState.selectedIndex}',
                  ),
                  widgetIndexInAllAnimatedComponents: 6,
                  slideVertically: false,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      true,
                  performTheAnimation: formState.shouldAnimateLogin,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          children: [
                            SizedBox(
                              height: 24.r,
                              width: 24.r,
                              child: Checkbox(
                                value: formState.rememberMe,
                                onChanged: formState.isAnyActionLoading
                                    ? null
                                    : registerCubit.setRememberMe,
                              ),
                            ),
                            SizedBox(width: 7.w),
                            Flexible(
                              child: Text(
                                'Remember me',
                                style: Theme.of(formContext)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(formContext)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: formState.isAnyActionLoading
                            ? null
                            : () => formContext.push(
                                AuthenticationRoutePaths.forgetPasswordScreen,
                              ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 8.h,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Forgot password?'),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                StartSlideFadeAnimationComponent(
                  key: ValueKey(
                    'register-login-button-${formState.selectedIndex}',
                  ),
                  widgetIndexInAllAnimatedComponents: 7,
                  slideVertically: true,
                  startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                      true,
                  performTheAnimation: formState.shouldAnimateLogin,
                  onLastComponentBuilt:
                      registerCubit.stopLoginAnimationAfterLastComponentBuilt,
                  child: SharedButton(
                    text: 'Log in',
                    icon: Icons.login_rounded,
                    isLoading: formState.isSigningIn,
                    func: formState.isAnyActionLoading
                        ? null
                        : registerCubit.signIn,
                  ),
                ),
              ],
            );
          },
    );
  }
}
