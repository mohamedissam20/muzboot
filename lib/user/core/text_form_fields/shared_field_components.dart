import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/color_manager.dart';
import '../utils/text_styles.dart';

class SharedFieldComponents {
  static TextAlignVertical textAlignVertical = TextAlignVertical.center;

  static double cursorHeight = 18.r;

  static Color cursorColor({required BuildContext context}) {
    return ColorManager.appMainColor(context: context);
  }

  static TextStyle fieldStyle({
    required BuildContext context,
    required bool isValidField,
  }) {
    final colors = Theme.of(context).colorScheme;
    return TextStyles.font14Regular(
      context: context,
    ).copyWith(color: colors.onSurface, height: 1.35);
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
        width: isValidField ? 1 : 1.4,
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
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }

  static BorderRadius get borderRadius => BorderRadius.circular(16.r);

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
    bool isDense = false,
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
      contentPadding: EdgeInsetsDirectional.fromSTEB(17.w, 16.h, 17.w, 16.h),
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
            minHeight: 52.h,
            minWidth: 44.r,
            maxHeight: 52.h,
            maxWidth: 44.r,
          ),
      suffixIconConstraints:
          suffixIconConstraints ??
          BoxConstraints(
            minHeight: 52.h,
            minWidth: 44.r,
            maxHeight: 52.h,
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
            ? ColorManager.themeReverseColor(
                context: context,
              ).withValues(alpha: 0.6)
            : ColorManager.error(context: context),
      ),
      hintText: hintText,
      hintStyle:
          hintStyle ??
          TextStyles.font14Regular(
            context: context,
          ).copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      suffix: suffix,
      counter: counter,
      counterText: counter == null ? counterText : null,
    );
  }
}
