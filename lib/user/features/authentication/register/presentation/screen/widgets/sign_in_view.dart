import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

import 'login_button.dart';
import 'login_form.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  Widget separator() => SizedBox(height: 16.h);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const LoginForm(),
        SizedBox(height: 18.h),
        BlocSelector<RegisterCubit, RegisterStates, bool>(
          selector: (RegisterStates state) => state.startLoading,
          builder: (buildContext, bool startLoading) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: startLoading
                  ? SizedBox(
                      key: const ValueKey('loading'),
                      height: 54.h,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : const SizedBox(
                      key: ValueKey('button'),
                      child: LoginButton(),
                    ),
            );
          },
        ),
      ],
    );
  }
}
