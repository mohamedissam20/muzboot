import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/functions/dialog.dart';

Future<void> handleBack({
  required BuildContext navigationContext,
  required bool showBackDialog,
}) async {
  if (!showBackDialog && navigationContext.mounted) {
    print("handleBack: pop");
    navigationContext.pop();
    return;
  }

  final shouldPop = await showAppDialog(
    context: navigationContext,
    title: 'Back',
    content: 'Are you sure you want to go back?',
    confirmText: 'Yes',
    cancelText: 'No',
    type: DialogType.warning,
  );

  if (shouldPop == true && navigationContext.mounted) {
    navigationContext.pop();
  }
}
