import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

/// Shared presentation for email and phone verification.
/// Channel-specific state and navigation remain in their feature screens.
class VerificationScreenBody extends StatelessWidget {
  final BuildContext navigationContext;
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;
  final bool clearText;
  final String? errorMessage;
  final String lottieName;
  final String title;
  final String bodyText;
  final String changeText;
  final VoidCallback onChangeTap;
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
    required this.errorMessage,
    required this.lottieName,
    required this.title,
    required this.bodyText,
    required this.changeText,
    required this.onChangeTap,
    required this.onCodeChanged,
    required this.onCodeComplete,
    required this.onResendTap,
    required this.onContinueTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BackScreen(
      showBackDialog: true,
      blockBackWhileLoading: startLoading,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 8.w,
          leading: IconButton(
            tooltip: 'Go back',
            onPressed: startLoading
                ? null
                : () => handleBack(
                    showBackDialog: true,
                    navigationContext: navigationContext,
                  ),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: startLoading ? colors.onSurfaceVariant : colors.onSurface,
            ),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.shopping_bag_rounded,
                  size: 20.r,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: 10.w),
              Text('Muzboot', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        body: AuthenticationBackdrop(
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 30.h),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth > 540
                          ? 500
                          : constraints.maxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (startLoading)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99.r),
                            child: const LinearProgressIndicator(minHeight: 3),
                          ),
                        SizedBox(height: 14.h),
                        Center(
                          child: AuthenticationMotionBadge(
                            lottieName: lottieName,
                          ),
                        ),
                        SizedBox(height: 23.h),
                        AuthenticationIntro(title: title, subtitle: bodyText),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: startLoading ? null : onChangeTap,
                            style: TextButton.styleFrom(
                              padding: EdgeInsetsDirectional.only(
                                start: 0,
                                end: 12.w,
                                top: 8.h,
                                bottom: 8.h,
                              ),
                              foregroundColor: colors.primary,
                            ),
                            icon: Icon(Icons.edit_outlined, size: 17.r),
                            label: Text(changeText),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        AuthenticationPanel(
                          padding: EdgeInsets.all(20.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'ENTER YOUR 6-DIGIT CODE',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.05,
                                    ),
                              ),
                              SizedBox(height: 18.h),
                              LayoutBuilder(
                                builder: (context, fieldConstraints) {
                                  final fieldMargin = 2.w;
                                  final fieldWidth =
                                      ((fieldConstraints.maxWidth -
                                                  12 * fieldMargin) /
                                              6)
                                          .clamp(34.r, 50.r)
                                          .toDouble();

                                  return OtpTextField(
                                    clearText: clearText,
                                    enabled: !startLoading,
                                    numberOfFields: 6,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    borderColor: colors.outlineVariant,
                                    disabledBorderColor: colors.outlineVariant,
                                    enabledBorderColor: colors.outlineVariant,
                                    focusedBorderColor: colors.primary,
                                    cursorColor: colors.primary,
                                    fillColor: colors.surfaceContainerLow,
                                    filled: true,
                                    borderWidth: 1.2,
                                    margin: EdgeInsets.symmetric(
                                      horizontal: fieldMargin,
                                    ),
                                    fieldWidth: fieldWidth,
                                    fieldHeight: 52.h,
                                    borderRadius: BorderRadius.circular(14.r),
                                    contentPadding: EdgeInsets.zero,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: colors.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                    showFieldAsBox: true,
                                    onCodeChanged: onCodeChanged,
                                    onSubmit: onCodeComplete,
                                  );
                                },
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: errorMessage == null
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: EdgeInsets.only(top: 14.h),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 10.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.errorContainer,
                                            borderRadius: BorderRadius.circular(
                                              14.r,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.error_outline_rounded,
                                                size: 18.r,
                                                color: colors.onErrorContainer,
                                              ),
                                              SizedBox(width: 8.w),
                                              Expanded(
                                                child: Text(
                                                  errorMessage!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: colors
                                                            .onErrorContainer,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              ),
                              SizedBox(height: 18.h),
                              SharedButton(
                                text: 'Continue',
                                icon: Icons.arrow_forward_rounded,
                                func: startLoading || !activeContinueButton
                                    ? null
                                    : onContinueTap,
                              ),
                              SizedBox(height: 12.h),
                              Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    Text(
                                      "Didn't receive the code?",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    TextButton.icon(
                                      onPressed: seconds > 0 || startLoading
                                          ? null
                                          : onResendTap,
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 8.h,
                                        ),
                                        foregroundColor: colors.primary,
                                        disabledForegroundColor:
                                            colors.onSurfaceVariant,
                                      ),
                                      icon: Icon(
                                        Icons.refresh_rounded,
                                        size: 18.r,
                                      ),
                                      label: AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        child: Text(
                                          seconds > 0
                                              ? 'Resend in 00:${seconds.toString().padLeft(2, '0')}'
                                              : 'Resend code',
                                          key: ValueKey(seconds > 0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          'Your code expires after 5 minutes.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
