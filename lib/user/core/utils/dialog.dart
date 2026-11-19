import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

enum DialogType { info, warning, success, error }

enum AppDialogAction { cancel, secondary, confirm }

Future<bool?> showAppDialog({
  required BuildContext context,
  required String title,
  required String content,
  String cancelText = "Cancel",
  String confirmText = "Confirm",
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
                color: Colors.black.withValues(alpha: 0.1),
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
                  color: _getDialogColor(
                    type,
                    dialogContext,
                  ).withValues(alpha: 0.1),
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
                      onPressed: () => Navigator.pop(dialogContext, false),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: ColorManager.grey(
                              context: dialogContext,
                            ).withValues(alpha: 0.2),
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
                        Navigator.pop(dialogContext, true);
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

Future<void> showAppJustOkDialog({
  required BuildContext context,
  required String title,
  required String content,
  String okText = "OK",
  bool barrierDismissible = false,
  DialogType type = DialogType.info,
  void Function()? onOk,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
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
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: _getDialogColor(
                    type,
                    dialogContext,
                  ).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getDialogIcon(type),
                  color: _getDialogColor(type, dialogContext),
                  size: 32.r,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                title,
                style: TextStyles.font20Bold(context: dialogContext),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                content,
                style: TextStyles.font14Regular(
                  context: dialogContext,
                ).copyWith(color: ColorManager.grey(context: dialogContext)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    onOk?.call();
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
                    okText,
                    style: TextStyles.font14Bold(
                      context: dialogContext,
                    ).copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<AppDialogAction?> showAppMultiActionDialog({
  required BuildContext context,
  required String title,
  required String content,
  String cancelText = "Cancel",
  String? secondaryText,
  String confirmText = "Confirm",
  DialogType type = DialogType.warning,
}) async {
  return showDialog<AppDialogAction>(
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
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: _getDialogColor(
                    type,
                    dialogContext,
                  ).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getDialogIcon(type),
                  color: _getDialogColor(type, dialogContext),
                  size: 32.r,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                title,
                style: TextStyles.font20Bold(context: dialogContext),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                content,
                style: TextStyles.font14Regular(
                  context: dialogContext,
                ).copyWith(color: ColorManager.grey(context: dialogContext)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.pop(dialogContext, AppDialogAction.cancel),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: ColorManager.grey(
                              context: dialogContext,
                            ).withValues(alpha: 0.2),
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
                  if (secondaryText != null) ...[
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(
                          dialogContext,
                          AppDialogAction.secondary,
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            side: BorderSide(
                              color: _getDialogColor(
                                type,
                                dialogContext,
                              ).withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        child: Text(
                          secondaryText,
                          style: TextStyles.font14Bold(context: dialogContext)
                              .copyWith(
                                color: _getDialogColor(type, dialogContext),
                              ),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(dialogContext, AppDialogAction.confirm),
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

Future<String?> showAppInputDialog({
  required BuildContext context,
  required String title,
  required String content,
  String cancelText = "Cancel",
  String confirmText = "Save",
  String hintText = "Enter value",
  String? initialValue,
  String? Function(String value)? validator,
  bool disableConfirmIfUnchanged = false,
  DialogType type = DialogType.info,
}) async {
  final controller = TextEditingController(text: initialValue ?? "");
  final initialNormalized = (initialValue ?? "").trim();

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      String currentValue = controller.text;

      String? computeError(String value) {
        final normalized = value.trim();
        if (validator != null) {
          return validator(normalized);
        }
        return null;
      }

      bool isUnchanged(String value) {
        if (!disableConfirmIfUnchanged) return false;
        return value.trim() == initialNormalized;
      }

      return StatefulBuilder(
        builder: (context, setState) {
          final errorText = computeError(currentValue);
          final canConfirm =
              currentValue.trim().isNotEmpty &&
              errorText == null &&
              !isUnchanged(currentValue);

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
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: _getDialogColor(
                        type,
                        dialogContext,
                      ).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getDialogIcon(type),
                      color: _getDialogColor(type, dialogContext),
                      size: 32.r,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    title,
                    style: TextStyles.font20Bold(context: dialogContext),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    content,
                    style: TextStyles.font14Regular(context: dialogContext)
                        .copyWith(
                          color: ColorManager.grey(context: dialogContext),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    onChanged: (value) {
                      setState(() {
                        currentValue = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: hintText,
                      errorText: errorText,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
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
                                ).withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          child: Text(
                            cancelText,
                            style: TextStyles.font14Bold(context: dialogContext)
                                .copyWith(
                                  color: ColorManager.grey(
                                    context: dialogContext,
                                  ),
                                ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: canConfirm
                              ? () {
                                  Navigator.pop(
                                    dialogContext,
                                    controller.text.trim(),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _getDialogColor(
                              type,
                              dialogContext,
                            ),
                            disabledBackgroundColor: _getDialogColor(
                              type,
                              dialogContext,
                            ).withValues(alpha: 0.4),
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
