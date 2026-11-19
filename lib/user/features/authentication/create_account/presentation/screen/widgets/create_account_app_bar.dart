import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/handle_back.dart';

AppBar createAccountAppBar({
  required BuildContext context,
  required bool startLoading,
}) {
  return AppBar(
    leading: IconButton(
      onPressed: startLoading
          ? null
          : () async {
              await handleBack(
                navigationContext: context,
                showBackDialog: true,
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
    title: Text("Create account"),
  );
}
