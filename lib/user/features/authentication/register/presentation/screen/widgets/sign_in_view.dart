import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/title_and_body.dart';

import 'login_button.dart';
import 'login_form.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  Widget separator() => SizedBox(height: 16.h);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TitleAndBody(titleText: "Welcome back", bodyText: "Login to your account to continue shopping"),
        separator(),
        const LoginForm(),
        separator(),
        BlocSelector<RegisterCubit, RegisterStates, bool>(
          selector: (RegisterStates state) => state.startLoading,
          builder: (_, bool startLoading) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: startLoading ? const SizedBox(key: ValueKey('loading'), child: CircularProgressIndicator()) : const SizedBox(key: ValueKey('button'), child: LoginButton()),
            );
          },
        ),
      ],
    );
  }
}
