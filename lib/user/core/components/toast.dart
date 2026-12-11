import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shopping/user/core/utils/app_theme.dart';

void showToast({
  required String text,
  required ToastStates state,
  BuildContext? context,
}) {
  final ColorScheme colors = context != null && context.mounted
      ? Theme.of(context).colorScheme
      : AppThemes.lightTheme.colorScheme;

  Fluttertoast.showToast(
    msg: text,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 5,
    backgroundColor: chooseToastColor(state, context: context),
    textColor: switch (state) {
      ToastStates.success => colors.onSecondary,
      ToastStates.error => colors.onError,
      ToastStates.warning => colors.onTertiary,
    },
    fontSize: 18.r,
  );
}

enum ToastStates { success, error, warning }

Color chooseToastColor(ToastStates state, {BuildContext? context}) {
  final ColorScheme colors = context != null && context.mounted
      ? Theme.of(context).colorScheme
      : AppThemes.lightTheme.colorScheme;

  switch (state) {
    case ToastStates.success:
      return colors.secondary;
    case ToastStates.error:
      return colors.error;
    case ToastStates.warning:
      return colors.tertiary;
  }
}
