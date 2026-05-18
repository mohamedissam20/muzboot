import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/color_manager.dart';
import '../utils/text_styles.dart';
import '../utils/app_constants.dart';

class SharedFieldComponents {
  static TextAlignVertical textAlignVertical = TextAlignVertical.center;

  static double cursorHeight = 15.r;

  static Color cursorColor({required BuildContext context}) {
    return ColorManager.appMainColor(context: context);
  }

  static TextStyle fieldStyle({
    required BuildContext context,
    required bool isValidField,
  }) {
    return TextStyles.font14Regular(context: context).copyWith(
      color: isValidField
          ? ColorManager.themeReverseColor(context: context)
          : ColorManager.error(context: context),
    );
  }

  static InputBorder enableBorder({
    required BuildContext context,
    required bool isValidField,
  }) {
    return OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isValidField
            ? ColorManager.themeReverseColor(context: context).withValues(alpha: 0.1)
            : ColorManager.error(context: context).withValues(alpha: 0.5),
        width: 1,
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
        width: 1.8,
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
        color: ColorManager.themeReverseColor(
          context: context,
        ).withValues(alpha: 0.05),
      ),
    );
  }

  static BorderRadius borderRadius = BorderRadius.circular(16.r);

  static Color formFieldFillColor({
    required bool isEnabled,
    required BuildContext context,
  }) {
    return isEnabled
        ? ColorManager.appMainColorReverse(context: context).withValues(alpha: 0.4)
        : ColorManager.grey(context: context).withValues(alpha: 0.1);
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
    bool isCollapsed = true,
    String counterText = "",
    BoxConstraints? prefixIconConstraints,
    BoxConstraints? suffixIconConstraints,
  }) {
    return InputDecoration(
      isDense: isDense,
      filled: filled,
      isCollapsed: isCollapsed,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
            minHeight: AppConstants.formFieldsAndButtonsHeight,
            minWidth: 44.r,
            maxHeight: AppConstants.formFieldsAndButtonsHeight,
            maxWidth: 44.r,
          ),
      suffixIconConstraints:
          suffixIconConstraints ??
          BoxConstraints(
            minHeight: AppConstants.formFieldsAndButtonsHeight,
            minWidth: 44.r,
            maxHeight: AppConstants.formFieldsAndButtonsHeight,
            maxWidth: 44.r,
          ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      floatingLabelStyle: TextStyles.font14Regular(context: context).copyWith(
        color: isValidField
            ? ColorManager.appMainColor(context: context)
            : ColorManager.error(context: context),
        fontWeight: FontWeight.bold,
      ),
      labelText: labelText,
      labelStyle: TextStyles.font14Regular(context: context).copyWith(
        color: isValidField
            ? ColorManager.themeReverseColor(context: context).withValues(alpha: 0.6)
            : ColorManager.error(context: context),
      ),
      hintText: hintText,
      hintStyle:
          hintStyle ??
          TextStyles.font14Regular(context: context).copyWith(
            color: ColorManager.themeReverseColor(
              context: context,
            ).withValues(alpha: 0.4),
          ),
      suffix: suffix,
      counter: counter,
      counterText: counter == null ? counterText : null,
    );
  }
}
