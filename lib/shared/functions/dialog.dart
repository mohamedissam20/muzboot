import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/utils/color_manager.dart';
import 'package:shopping/shared/utils/text_styles.dart';

enum DialogType { info, warning, success, error }

Future<void> showAppDialog({
  required BuildContext context,
  required String title,
  required String content,
  String cancelText = "Cancel",
  String confirmText = "Confirm",
  VoidCallback? onConfirm,
  DialogType type = DialogType.warning,
}) async {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: ColorManager.themeSameColor(context: dialogContext),
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Section
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: _getDialogColor(type, dialogContext).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getDialogIcon(type),
                  color: _getDialogColor(type, dialogContext),
                  size: 32.r,
                ),
              ),
              SizedBox(height: 20.h),
              // Title
              Text(
                title,
                style: TextStyles.font20Bold(context: dialogContext),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              // Content
              Text(
                content,
                style: TextStyles.font14Regular(
                  context: dialogContext,
                ).copyWith(color: ColorManager.grey(context: dialogContext)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              // Buttons Row
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: ColorManager.grey(
                              context: dialogContext,
                            ).withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: Text(
                        cancelText,
                        style: TextStyles.font14Bold(context: dialogContext)
                            .copyWith(
                              color: ColorManager.grey(context: dialogContext),
                            ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        if (onConfirm != null) onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getDialogColor(type, dialogContext),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        confirmText,
                        style: TextStyles.font14Bold(
                          context: dialogContext,
                        ).copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Color _getDialogColor(DialogType type, BuildContext context) {
  switch (type) {
    case DialogType.info:
      return Colors.blue;
    case DialogType.warning:
      return Colors.orange;
    case DialogType.success:
      return Colors.green;
    case DialogType.error:
      return Colors.red;
  }
}

IconData _getDialogIcon(DialogType type) {
  switch (type) {
    case DialogType.info:
      return Icons.info_outline;
    case DialogType.warning:
      return Icons.warning_amber_rounded;
    case DialogType.success:
      return Icons.check_circle_outline;
    case DialogType.error:
      return Icons.error_outline;
  }
}
