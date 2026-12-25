import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/modules/authentication/core/components/authentication_visual_components.dart';

class VerificationCodeFields extends StatefulWidget {
  final bool clearText;
  final bool enabled;
  final double fieldMargin;
  final double fieldWidth;
  final double fieldHeight;
  final void Function(String value) onCodeChanged;
  final void Function(String code) onCodeComplete;

  const VerificationCodeFields({
    super.key,
    required this.clearText,
    required this.enabled,
    required this.fieldMargin,
    required this.fieldWidth,
    required this.fieldHeight,
    required this.onCodeChanged,
    required this.onCodeComplete,
  });

  @override
  State<VerificationCodeFields> createState() => VerificationCodeFieldsState();
}

class VerificationCodeFieldsState extends State<VerificationCodeFields> {
  late final List<TextEditingController> codeControllers;
  late final List<FocusNode> codeFocusNodes;

  @override
  void initState() {
    super.initState();
    codeControllers = List<TextEditingController>.generate(
      6,
      (int index) => TextEditingController(),
    );
    codeFocusNodes = List<FocusNode>.generate(6, (int index) => FocusNode());
  }

  @override
  void didUpdateWidget(VerificationCodeFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clearText && !oldWidget.clearText) clearCode();
  }

  @override
  void dispose() {
    for (final TextEditingController controller in codeControllers) {
      controller.dispose();
    }
    for (final FocusNode focusNode in codeFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void clearCode() {
    for (final TextEditingController controller in codeControllers) {
      controller.clear();
    }
  }

  void handleCodeChanged(int index, String value) {
    if (value.length > 1) {
      final int startIndex = value.length == 6 ? 0 : index;
      for (
        int digitPosition = 0;
        digitPosition < value.length && startIndex + digitPosition < 6;
        digitPosition++
      ) {
        final String digit = value[digitPosition];
        final TextEditingController controller =
            codeControllers[startIndex + digitPosition];
        controller.value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }
      for (
        int fieldIndex = startIndex + value.length;
        fieldIndex < 6;
        fieldIndex++
      ) {
        codeControllers[fieldIndex].clear();
      }
      final int lastUpdatedIndex = math
          .min(startIndex + value.length - 1, 5)
          .toInt();
      codeFocusNodes[lastUpdatedIndex].requestFocus();
    } else if (value.isNotEmpty && index < 5) {
      codeFocusNodes[index + 1].requestFocus();
    }

    final String code = codeControllers
        .map((TextEditingController controller) => controller.text)
        .join();
    widget.onCodeChanged(code);
    if (code.length == 6) widget.onCodeComplete(code);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextStyle? codeStyle = Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: colors.onSurface, fontWeight: FontWeight.w700);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(6, (int index) {
        final TextEditingController controller = codeControllers[index];
        final FocusNode focusNode = codeFocusNodes[index];
        final BorderRadius borderRadius = BorderRadius.circular(14.r);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.fieldMargin),
          child: SizedBox(
            width: widget.fieldWidth,
            height: widget.fieldHeight,
            child: Semantics(
              label: 'Digit ${index + 1} of 6',
              child: Focus(
                onKeyEvent: (FocusNode node, KeyEvent event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace &&
                      controller.text.isEmpty &&
                      index > 0) {
                    codeFocusNodes[index - 1].requestFocus();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: widget.enabled,
                  autofocus: index == 0,
                  keyboardType: TextInputType.number,
                  textInputAction: index == 5
                      ? TextInputAction.done
                      : TextInputAction.next,
                  textAlign: TextAlign.center,
                  style: codeStyle,
                  cursorColor: colors.primary,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofillHints: index == 0
                      ? const <String>[AutofillHints.oneTimeCode]
                      : null,
                  onTap: () {
                    controller.selection = TextSelection.collapsed(
                      offset: controller.text.length,
                    );
                  },
                  onChanged: (String value) => handleCodeChanged(index, value),
                  onSubmitted: (String value) {
                    if (index < 5) {
                      codeFocusNodes[index + 1].requestFocus();
                    } else {
                      focusNode.unfocus();
                    }
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: borderRadius,
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: borderRadius,
                      borderSide: BorderSide(
                        color: colors.outlineVariant,
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: borderRadius,
                      borderSide: BorderSide(color: colors.primary, width: 1.6),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: borderRadius,
                      borderSide: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Shared presentation for email and phone verification.
/// Channel-specific state and navigation remain in their feature screens.
class VerificationScreenBody extends StatelessWidget {
  final bool startLoading;
  final bool? continueIsLoading;
  final bool? resendIsLoading;
  final int seconds;
  final bool activeContinueButton;
  final bool clearText;
  final String? errorMessage;
  final String lottieName;
  final String brandName;
  final String title;
  final String bodyText;
  final String footnoteMessage;
  final String changeText;
  final VoidCallback onChangeTap;
  final void Function(String value) onCodeChanged;
  final void Function(String code) onCodeComplete;
  final VoidCallback onResendTap;
  final VoidCallback onContinueTap;
  final Widget? secondaryAction;

  const VerificationScreenBody({
    super.key,
    required this.startLoading,
    this.continueIsLoading,
    this.resendIsLoading,
    required this.seconds,
    required this.activeContinueButton,
    required this.clearText,
    required this.errorMessage,
    required this.lottieName,
    this.brandName = 'Muzboot',
    required this.title,
    required this.bodyText,
    this.footnoteMessage = 'Your code expires after 5 minutes.',
    required this.changeText,
    required this.onChangeTap,
    required this.onCodeChanged,
    required this.onCodeComplete,
    required this.onResendTap,
    required this.onContinueTap,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isContinueLoading = continueIsLoading ?? startLoading;
    final bool isResendLoading = resendIsLoading ?? false;
    final int safeSeconds = seconds < 0 ? 0 : seconds;
    final int minutes = safeSeconds ~/ 60;
    final int remainingSeconds = safeSeconds % 60;
    final String formattedCountdown =
        '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';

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
                : () {
                    Navigator.of(context).maybePop();
                  },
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
              Text(brandName, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        body: AuthenticationPageContent(
          padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (startLoading)
                ClipRRect(
                  borderRadius: BorderRadius.circular(99.r),
                  child: const LinearProgressIndicator(minHeight: 3),
                ),
              SizedBox(height: 14.h),
              Center(child: AuthenticationMotionBadge(lottieName: lottieName)),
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
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.05,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    LayoutBuilder(
                      builder:
                          (
                            BuildContext context,
                            BoxConstraints fieldConstraints,
                          ) {
                            final double fieldMargin = 2.w;
                            final double availableFieldWidth = math
                                .max(
                                  0.0,
                                  fieldConstraints.maxWidth - 12 * fieldMargin,
                                )
                                .toDouble();
                            final double preferredFieldWidth =
                                availableFieldWidth / 6;
                            final double fieldWidth = math
                                .min(preferredFieldWidth, 50.r)
                                .toDouble();

                            return VerificationCodeFields(
                              clearText: clearText,
                              enabled: !startLoading,
                              fieldMargin: fieldMargin,
                              fieldWidth: fieldWidth,
                              fieldHeight: 52.h,
                              onCodeChanged: onCodeChanged,
                              onCodeComplete: onCodeComplete,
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
                              child: Semantics(
                                liveRegion: true,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.errorContainer,
                                    borderRadius: BorderRadius.circular(14.r),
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
                                                color: colors.onErrorContainer,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                    SizedBox(height: 18.h),
                    SharedButton(
                      text: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      isLoading: isContinueLoading,
                      loadingLabel: 'Verifying code',
                      func: activeContinueButton && !startLoading
                          ? onContinueTap
                          : null,
                    ),
                    SizedBox(height: 12.h),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            "Didn't receive the code?",
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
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
                              disabledForegroundColor: colors.onSurfaceVariant,
                            ),
                            icon: isResendLoading
                                ? SizedBox(
                                    width: 16.r,
                                    height: 16.r,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.r,
                                      color: colors.primary,
                                      semanticsLabel: 'Resending code',
                                    ),
                                  )
                                : Icon(Icons.refresh_rounded, size: 18.r),
                            label: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Text(
                                seconds > 0
                                    ? 'Resend in $formattedCountdown'
                                    : isResendLoading
                                    ? 'Resending code'
                                    : 'Resend code',
                                key: ValueKey(seconds > 0),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (secondaryAction != null) ...[
                      SizedBox(height: 4.h),
                      Center(child: secondaryAction!),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                footnoteMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
