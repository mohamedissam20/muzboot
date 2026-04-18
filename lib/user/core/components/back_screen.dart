import 'package:flutter/material.dart';
import 'package:shopping/user/core/functions/handle_back.dart';

class BackScreen extends StatelessWidget {
  final bool blockBackWhileLoading;
  final bool showBackDialog;
  final Widget child;

  const BackScreen({
    super.key,
    required this.showBackDialog,
    required this.blockBackWhileLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || blockBackWhileLoading) return;
        await handleBack(
          navigationContext: context,
          showBackDialog: showBackDialog,
        );
      },
      child: child,
    );
  }
}
