import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/authentication/widgets.dart';

/// A shared UI widget for both email and phone verification screens.
/// All bloc-specific logic (navigation, state selection) stays in the
/// individual screen files. This widget is purely presentational.
class VerificationScreenBody extends StatelessWidget {
  final BuildContext navigationContext;

  // State values
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;
  final bool clearText;

  // Content
  final String lottieName;
  final String title;
  final String bodyText;
  final String changeText;

  // Callbacks
  final void Function(String value) onCodeChanged;
  final void Function(String code) onCodeComplete;
  final VoidCallback onResendTap;
  final VoidCallback onContinueTap;

  const VerificationScreenBody({
    super.key,
    required this.navigationContext,
    required this.startLoading,
    required this.seconds,
    required this.activeContinueButton,
    required this.clearText,
    required this.lottieName,
    required this.title,
    required this.bodyText,
    required this.changeText,
    required this.onCodeChanged,
    required this.onCodeComplete,
    required this.onResendTap,
    required this.onContinueTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      showBackDialog: true,
                      navigationContext: navigationContext,
                    );
                  },
            padding: EdgeInsetsDirectional.zero,
            icon: Icon(
              Icons.arrow_back_ios,
              size: 24.r,
              color: startLoading
                  ? ColorManager.grey(context: context)
                  : ColorManager.themeReverseColor(context: context),
            ),
          ),
          title: Text(title),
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
                    AuthenticationWidgets.logo(lottieName: lottieName),
                    AuthenticationWidgets.title(context: context, text: title),
                    AuthenticationWidgets.body(context: context, text: bodyText),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: startLoading
                              ? null
                              : () async {
                                  await handleBack(
                                    showBackDialog: true,
                                    navigationContext: navigationContext,
                                  );
                                },
                          child: Text(
                            textAlign: TextAlign.start,
                            changeText,
                            style: TextStyles.font17Regular(context: context)
                                .copyWith(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    OtpTextField(
                      clearText: clearText,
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
                      textStyle: TextStyles.font14Regular(context: context),
                      showFieldAsBox: true,
                      inputFormatters: const [],
                      onCodeChanged: onCodeChanged,
                      onSubmit: onCodeComplete,
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: SharedButton(
                            text: "Continue",
                            func: startLoading || !activeContinueButton
                                ? null
                                : onContinueTap,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: SharedButton(
                            text:
                                "Resend code ${seconds != 0 ? "00:${seconds.toString().padLeft(2, '0')}" : ""}",
                            func: seconds != 0 || startLoading ? null : onResendTap,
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
  }
}
