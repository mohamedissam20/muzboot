import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/dialog.dart';

Future<void> handleBack({
  required BuildContext navigationContext,
  required bool showBackDialog,
  VoidCallback? specialBackFunction,
}) async {
  if (!navigationContext.mounted) return;

  if (!showBackDialog) {
    if (specialBackFunction != null) {
      specialBackFunction();
    } else {
      navigationContext.pop();
    }
    return;
  }

  final bool? shouldPop = await showAppDialog(
    context: navigationContext,
    title: 'Back',
    content: 'Are you sure you want to go back?',
    confirmText: 'Yes',
    cancelText: 'No',
    type: DialogType.warning,
  );

  if (shouldPop == true && navigationContext.mounted) {
    if (specialBackFunction != null) {
      specialBackFunction();
    } else {
      navigationContext.pop();
    }
  }
}
