import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/views/email_form_field_with_verification_button.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

import '../../check_email_and_send_verification/presentation/check_email/screen/check_mail_screen.dart';
import '../controller/forget_password_cubit.dart';
import '../controller/forget_password_states.dart';
import 'package:go_router/go_router.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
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
          return BackScreen(
            showBackDialog: true,
            blockBackWhileLoading: startLoading,
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: startLoading
                      ? null
                      : () async {
                          await handleBack(
                            navigationContext: selectorContext,
                            showBackDialog: true,
                          );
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
                          const ForgetPasswordFieldAndButton(),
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


class ForgetPasswordFieldAndButton extends StatelessWidget {
  const ForgetPasswordFieldAndButton({super.key});

  @override
  Widget build(BuildContext context) {
    final ForgetPasswordCubit cubit = context.read<ForgetPasswordCubit>();
    return BlocSelector<ForgetPasswordCubit,ForgetPasswordStates,bool>(
      selector: (ForgetPasswordStates state) => state.startLoading,
      builder: (_, bool startLoading) {
        return EmailFormFieldWithVerificationButton(
            cubit: cubit.emailCubit,
            isEmailMustBeExists: true,
            isStartLoadingPage: startLoading,
          );
      }
    );
  }
}