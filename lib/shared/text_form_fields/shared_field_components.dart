import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/color_manager.dart';
import '../utils/text_styles.dart';
import '../app_constants.dart';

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
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: isValidField
            ? ColorManager.themeReverseColor(context: context)
            : ColorManager.error(context: context),
      ),
    );
  }

  static InputBorder focusedBorder({
    required BuildContext context,
    required bool isValidField,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: isValidField
            ? ColorManager.appMainColor(context: context)
            : ColorManager.error(context: context),
      ),
    );
  }

  static InputBorder border() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
    );
  }

  static InputBorder disabledBorder({required BuildContext context}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(
        color: ColorManager.themeReverseColor(context: context),
      ),
    );
  }

  static Color formFieldFillColor({
    required bool isEnabled,
    required BuildContext context,
  }) {
    return isEnabled
        ? ColorManager.appMainColorReverse(context: context)
        : ColorManager.grey(context: context);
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
      fillColor: formFieldFillColor(isEnabled: isEnabled, context: context),
      enabledBorder: enableBorder(context: context, isValidField: isValidField),
      focusedBorder: focusedBorder(context: context, isValidField: isValidField),
      border: border(),
      disabledBorder: disabledBorder(context: context),
      prefixIconConstraints: prefixIconConstraints ??
          BoxConstraints(
            minHeight: AppConstants.formFieldsAndButtonsHeight,
            minWidth: 33.r,
            maxHeight: AppConstants.formFieldsAndButtonsHeight,
            maxWidth: 33.r,
          ),
      suffixIconConstraints: suffixIconConstraints ??
          BoxConstraints(
            minHeight: AppConstants.formFieldsAndButtonsHeight,
            minWidth: 33.r,
            maxHeight: AppConstants.formFieldsAndButtonsHeight,
            maxWidth: 33.r,
          ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      labelText: labelText,
      labelStyle: TextStyles.font14Regular(context: context).copyWith(
        color: isValidField
            ? ColorManager.themeReverseColor(context: context)
            : ColorManager.error(context: context),
      ),
      hintText: hintText,
      hintStyle: hintStyle,
      suffix: suffix,
      counter: counter,
      counterText: counter == null ? counterText : null,
    );
  }
}