import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/color_manager.dart';
import '../utils/text_styles.dart';

class SharedFieldComponents {
  static TextAlignVertical textAlignVertical = TextAlignVertical.center;

  static double cursorHeight = 16.r;

  static Color cursorColor({required BuildContext context}) {
    return ColorManager.appMainColor(context: context);
  }

  static TextStyle fieldStyle({
    required BuildContext context,
    required bool isValidField,
  }) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return TextStyles.font14Regular(context: context)
        .copyWith(color: colors.onSurface, height: 1.2);
  }

  static Color iconColor({
    required BuildContext context,
    required bool isValidField,
  }) {
    return isValidField
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : ColorManager.error(context: context);
  }

  static InputBorder enableBorder({
    required BuildContext context,
    required bool isValidField,
  }) {
    return OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isValidField
            ? Theme.of(context).colorScheme.outlineVariant
            : ColorManager.error(context: context).withValues(alpha: 0.75),
        width: isValidField ? 1 : 1.3,
      ),
    );
  }

  static InputBorder focusedBorder({
    required BuildContext context,
    required bool isValidField,
  }) {
    return OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isValidField
            ? ColorManager.appMainColor(context: context)
            : ColorManager.error(context: context),
        width: 1.5,
      ),
    );
  }

  static InputBorder border() {
    return OutlineInputBorder(borderRadius: borderRadius);
  }

  static InputBorder disabledBorder({required BuildContext context}) {
    return OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }

  static BorderRadius get borderRadius => BorderRadius.circular(14.r);

  static Color formFieldFillColor({
    required bool isEnabled,
    required BuildContext context,
  }) {
    final colors = Theme.of(context).colorScheme;
    return isEnabled ? colors.surfaceContainerLow : colors.surfaceContainerHigh;
  }

  static InputDecoration decoration({
    required BuildContext context,
    required bool isValidField,
    required bool isEnabled,
    String? labelText,
    String? hintText,
    TextStyle? hintStyle,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Widget? suffix,
    Widget? counter,
    bool isDense = true,
    bool filled = true,
    bool isCollapsed = false,
    String counterText = "",
    BoxConstraints? prefixIconConstraints,
    BoxConstraints? suffixIconConstraints,
  }) {
    return InputDecoration(
      isDense: isDense,
      filled: filled,
      isCollapsed: isCollapsed,
      alignLabelWithHint: true,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      errorMaxLines: 2,
      helperMaxLines: 2,
      contentPadding: EdgeInsetsDirectional.fromSTEB(14.w, 11.h, 14.w, 11.h),
      fillColor: formFieldFillColor(isEnabled: isEnabled, context: context),
      enabledBorder: enableBorder(context: context, isValidField: isValidField),
      focusedBorder: focusedBorder(
        context: context,
        isValidField: isValidField,
      ),
      border: border(),
      disabledBorder: disabledBorder(context: context),
      prefixIconConstraints:
          prefixIconConstraints ??
          BoxConstraints(
            minHeight: 48.h,
            minWidth: 42.r,
            maxHeight: 48.h,
            maxWidth: 44.r,
          ),
      suffixIconConstraints:
          suffixIconConstraints ??
          BoxConstraints(
            minHeight: 48.h,
            minWidth: 44.r,
            maxHeight: 48.h,
            maxWidth: 44.r,
          ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      floatingLabelStyle: TextStyles.font12Medium(context: context).copyWith(
        color: isValidField
            ? ColorManager.appMainColor(context: context)
            : ColorManager.error(context: context),
        fontWeight: FontWeight.w600,
      ),
      labelText: labelText,
      labelStyle: TextStyles.font13Regular(context: context).copyWith(
        color: isValidField
            ? ColorManager.themeReverseColor(context: context)
                  .withValues(alpha: 0.6)
            : ColorManager.error(context: context),
      ),
      hintText: hintText,
      hintStyle:
          hintStyle ??
          TextStyles.font13Regular(context: context)
              .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      suffix: suffix,
      counter: counter,
      counterText: counter == null ? counterText : null,
    );
  }

  static InputDecorationTheme dropdownInputDecorationTheme({
    required BuildContext context,
    required bool isValidField,
    required bool isEnabled,
  }) {
    final InputDecoration sharedDecoration = decoration(
      context: context,
      isValidField: isValidField,
      isEnabled: isEnabled,
    );
    final InputDecorationThemeData appInputDecorationTheme = Theme.of(context)
        .inputDecorationTheme;

    return InputDecorationTheme(
      isDense: sharedDecoration.isDense,
      filled: sharedDecoration.filled,
      fillColor: sharedDecoration.fillColor,
      isCollapsed: sharedDecoration.isCollapsed,
      alignLabelWithHint: sharedDecoration.alignLabelWithHint,
      floatingLabelBehavior: sharedDecoration.floatingLabelBehavior,
      errorMaxLines: sharedDecoration.errorMaxLines,
      helperMaxLines: sharedDecoration.helperMaxLines,
      contentPadding: sharedDecoration.contentPadding,
      prefixIconConstraints: sharedDecoration.prefixIconConstraints,
      suffixIconConstraints: sharedDecoration.suffixIconConstraints,
      border: sharedDecoration.border,
      enabledBorder: isValidField
          ? sharedDecoration.enabledBorder
          : appInputDecorationTheme.errorBorder ??
                sharedDecoration.enabledBorder,
      focusedBorder: isValidField
          ? sharedDecoration.focusedBorder
          : appInputDecorationTheme.focusedErrorBorder ??
                sharedDecoration.focusedBorder,
      disabledBorder: sharedDecoration.disabledBorder,
      errorBorder: appInputDecorationTheme.errorBorder,
      focusedErrorBorder: appInputDecorationTheme.focusedErrorBorder,
      floatingLabelStyle: sharedDecoration.floatingLabelStyle,
      labelStyle: sharedDecoration.labelStyle,
      hintStyle: sharedDecoration.hintStyle,
      errorStyle: appInputDecorationTheme.errorStyle,
    );
  }
}
