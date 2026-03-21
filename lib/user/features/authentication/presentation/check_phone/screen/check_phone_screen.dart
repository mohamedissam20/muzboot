import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/user/features/authentication/presentation/widgets.dart';
import '../controller/check_phone_cubit.dart';
import '../controller/check_phone_states.dart';

class CheckPhoneScreen extends StatelessWidget {
  final String phone;
  const CheckPhoneScreen({super.key, required this.phone});

  @override
  Widget build(BuildContext navigationContext) {
    final CheckPhoneCubit cubit = navigationContext.read<CheckPhoneCubit>();

    return BlocListener<CheckPhoneCubit, CheckPhoneStates>(
      listener: (BuildContext listenerContext, CheckPhoneStates state) {
        if (state is SuccessfulState) {
          navigationContext.pop(true);
        } else if (state is FailToSendPhone) {
          navigationContext.pop();
        }
      },
      child: BlocSelector<CheckPhoneCubit, CheckPhoneStates, bool>(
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
                title: Text("Check Phone"),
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
                            lottieName: 'phoneVerificationLottie',
                          ),
                          AuthenticationWidgets.title(
                            context: selectorContext,
                            text: "Verify Phone",
                          ),
                          AuthenticationWidgets.body(
                            context: selectorContext,
                            text: "We have sent code verification to $phone",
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
                                  "Change Phone ?",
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
                                      CheckPhoneCubit,
                                      CheckPhoneStates,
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
                                      CheckPhoneCubit,
                                      CheckPhoneStates,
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
