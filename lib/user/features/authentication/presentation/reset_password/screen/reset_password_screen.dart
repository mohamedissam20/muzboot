import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/user/features/authentication/presentation/reset_password/controller/reset_password_states.dart';
import 'package:shopping/user/features/authentication/presentation/widgets.dart';
import '../../../../../../shared/components/loading_dialog.dart';
import '../controller/reset_password_cubit.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  Widget build(BuildContext navigationContext) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: SizedBox.shrink(),
            title: Text("Reset password"),
          ),
          body: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: 8.w,
              vertical: 8.h,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Column(
                  children: [
                    AuthenticationWidgets.logo(
                      lottieName: 'resetPasswordLottie',
                    ),
                    SizedBox(height: 16.h),
                    AuthenticationWidgets.title(
                      context: navigationContext,
                      text: "Reset Password",
                    ),
                    AuthenticationWidgets.body(
                      context: navigationContext,
                      text: "We have sent reset password email to $email",
                    ),
                    SizedBox(height: 16.h),
                    SharedButton(
                      text: 'Back To Login Page',
                      func: () {
                        navigationContext.go(Routes.registerScreen);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        BlocSelector<ResetPasswordCubit, ResetPasswordStates, bool>(
          selector: (ResetPasswordStates state) => state.startLoading,
          builder: (BuildContext selectorContext, bool startLoading) {
            return ConditionalBuilder(
              condition: startLoading,
              builder: (_) => Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black45,
                child: LoadingDialog(
                  title: "Please wait...",
                  message: "Sending reset password email",
                ),
              ),
              fallback: (_) => SizedBox.shrink(),
            );
          },
        ),
      ],
    );
  }
}
