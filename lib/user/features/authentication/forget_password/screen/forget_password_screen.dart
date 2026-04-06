import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/methods/authentication_methods/email_check_and_send_verification/presentation/conditional_email_form_field/conditional_email_form_field.dart';
import 'package:shopping/shared/utils/color_manager.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

import '../../../../../shared/components/shared_button.dart';
import '../../../../../shared/methods/authentication_methods/email_check_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import '../controller/forget_password_cubit.dart';
import '../controller/forget_password_states.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final ForgetPasswordCubit cubit = navigationContext
        .read<ForgetPasswordCubit>();

    return BlocListener<ForgetPasswordCubit, ForgetPasswordStates>(
      listener: (BuildContext listenerContext, ForgetPasswordStates state) {
        if (state is SuccessfulState) {
          listenerContext.push(
            Routes.checkMailScreen,
            extra: EmailParametersModel(
              email: state.email,
              isComingFromForgetPasswordScreen: true,
            ),
          );
        }
      },
      child: BlocSelector<ForgetPasswordCubit, ForgetPasswordStates, bool>(
        selector: (ForgetPasswordStates state) => state.startLoading,
        builder: (BuildContext selectorContext, bool startLoading) {
          return WillPopScope(
            onWillPop: startLoading
                ? () async => false
                : () async {
                    navigationContext.pop();
                    return false;
                  },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: startLoading
                      ? null
                      : () {
                          navigationContext.pop();
                        },
                  padding: EdgeInsetsDirectional.zero,
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 24.r,
                    color: startLoading
                        ? ColorManager.grey(context: selectorContext)
                        : ColorManager.themeReverseColor(
                            context: selectorContext,
                          ),
                  ),
                ),
                title: Text("Forget password"),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(8.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          ConditionalBuilder(
                            condition: startLoading,
                            builder: (context) =>
                                const LinearProgressIndicator(),
                            fallback: (context) => const SizedBox.shrink(),
                          ),
                          AuthenticationWidgets.logo(
                            lottieName: 'forgetPasswordLottie',
                          ),
                          SizedBox(height: 16.h),
                          AuthenticationWidgets.title(
                            context: selectorContext,
                            text: "Forgot Password",
                          ),
                          AuthenticationWidgets.body(
                            context: selectorContext,
                            text:
                                "Enter the email associated with your account and we will send code verification to your email",
                          ),
                          SizedBox(height: 16.h),
                          ConditionalEmailFormField(
                            cubit: cubit.emailCubit,
                            isEnabled: !startLoading,
                            labelText: "Email",
                            isEmailMustBeExists: true,
                          ),
                          SizedBox(height: 16.h),
                          SharedButton(
                            text: "send",
                            func: startLoading
                                ? null
                                : () {
                                    FocusScope.of(selectorContext).unfocus();
                                    cubit.check();
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
