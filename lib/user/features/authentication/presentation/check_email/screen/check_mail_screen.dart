import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/user/features/authentication/presentation/widgets.dart';

import '../../../../../core/routes.dart';
import '../controller/check_email_cubit.dart';
import '../controller/check_email_states.dart';

class EmailParametersModel extends Equatable {
  final String email;
  final bool isComingFromForgetPasswordScreen;

  const EmailParametersModel({
    required this.email,
    required this.isComingFromForgetPasswordScreen,
  });

  @override
  List<Object?> get props => [email, isComingFromForgetPasswordScreen];
}

class CheckMailScreen extends StatelessWidget {
  final EmailParametersModel emailParametersModel;
  const CheckMailScreen({super.key, required this.emailParametersModel});

  @override
  Widget build(BuildContext navigationContext) {
    final CheckMailCubit cubit = navigationContext.read<CheckMailCubit>();

    return BlocListener<CheckMailCubit, CheckMailStates>(
      listener: (BuildContext listenerContext, CheckMailStates state) {
        if (state is SuccessfulState) {
          if (emailParametersModel.isComingFromForgetPasswordScreen) {
            navigationContext.go(
              Routes.resetPasswordScreen,
              extra: emailParametersModel.email,
            );
          } else {
            navigationContext.replace(
              Routes.createAccountScreen,
              extra: emailParametersModel.email,
            );
          }
        } else if (state is FailToSendEmail) {
          navigationContext.pop();
        }
      },
      child: BlocSelector<CheckMailCubit, CheckMailStates, bool>(
        selector: (state) => state.startLoading,
        builder: (BuildContext selectorContext, bool startLoading) {
          return WillPopScope(
            onWillPop: startLoading
                ? () async {
                    return false;
                  }
                : () async {
                    await cubit.backDialog(
                      context: selectorContext,
                      navigationContext: navigationContext,
                    );
                    return false;
                  },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: startLoading
                      ? null
                      : () async {
                          await cubit.backDialog(
                            context: selectorContext,
                            navigationContext: navigationContext,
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
                title: Text("Check Mail"),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(8.0.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      ConditionalBuilder(
                        condition: startLoading,
                        builder: (_) => const LinearProgressIndicator(),
                        fallback: (_) => const SizedBox.shrink(),
                      ),
                      Column(
                        children: [
                          AuthenticationWidgets.logo(
                            lottieName: 'emailVerificationLottie',
                          ),
                          AuthenticationWidgets.title(
                            context: selectorContext,
                            text: "Verify Email",
                          ),
                          AuthenticationWidgets.body(
                            context: selectorContext,
                            text:
                                "We have sent code verification to ${emailParametersModel.email}",
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: startLoading
                                    ? null
                                    : () async {
                                        await cubit.backDialog(
                                          context: selectorContext,
                                          navigationContext: navigationContext,
                                        );
                                      },
                                child: Text(
                                  textAlign: TextAlign.start,
                                  "Change Email ?",
                                  style: TextStyles.font17Regular(
                                    context: selectorContext,
                                  ).copyWith(color: Colors.green),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          OtpTextField(
                            clearText: cubit.clearText,
                            enabled: !startLoading,
                            numberOfFields: 6,
                            borderColor: Colors.grey,
                            disabledBorderColor: Colors.grey,
                            enabledBorderColor: Colors.grey,
                            focusedBorderColor: Colors.green,
                            borderWidth: 1,
                            fieldWidth: 46.r,
                            fieldHeight: 50.r,
                            borderRadius: BorderRadius.circular(10.r),
                            textStyle: TextStyles.font14Regular(
                              context: selectorContext,
                            ),
                            showFieldAsBox: true,
                            inputFormatters: [
                              // FilteringTextInputFormatter.digitsOnly,
                            ],
                            onCodeChanged: (value) {
                              if (cubit.clearText) {
                                cubit.clearText = false;
                              }
                              if (value.isEmpty) {
                                cubit.myCode = null;
                                cubit.enableOrDisableContinueButton(false);
                              }
                            },
                            onSubmit: (code) {
                              cubit.myCode = code;
                              cubit.enableOrDisableContinueButton(true);
                            },
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            children: [
                              Expanded(
                                child:
                                    BlocSelector<
                                      CheckMailCubit,
                                      CheckMailStates,
                                      bool
                                    >(
                                      selector: (state) =>
                                          state.activeContinueButton,
                                      builder:
                                          (
                                            BuildContext continueButtonContext,
                                            bool activeContinueButton,
                                          ) {
                                            return SharedButton(
                                              text: "Continue",
                                              func:
                                                  startLoading ||
                                                      !activeContinueButton
                                                  ? null
                                                  : () {
                                                      cubit.submitCode(
                                                        cubit.myCode!,
                                                      );
                                                    },
                                            );
                                          },
                                    ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child:
                                    BlocSelector<
                                      CheckMailCubit,
                                      CheckMailStates,
                                      int
                                    >(
                                      selector: (state) => state.seconds,
                                      builder:
                                          (
                                            BuildContext
                                            resendCodeSelectorContext,
                                            seconds,
                                          ) {
                                            return SharedButton(
                                              text:
                                                  "Resend code ${seconds != 0 ? "00:${seconds.toString().padLeft(2, '0')}" : ""}",
                                              func: seconds != 0 || startLoading
                                                  ? null
                                                  : () {},
                                            );
                                          },
                                    ),
                              ),
                            ],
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
