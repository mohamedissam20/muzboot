import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/utils/dialog.dart';

class BackScreen extends StatefulWidget {
  final bool blockBackWhileLoading;
  final bool showBackDialog;
  final VoidCallback? specialBackFunction;
  final Widget child;

  const BackScreen({
    super.key,
    required this.showBackDialog,
    required this.blockBackWhileLoading,
    required this.child,
    this.specialBackFunction,
  });

  @override
  State<BackScreen> createState() => BackScreenState();
}

class BackScreenState extends State<BackScreen> {
  bool isConfirmingBack = false;

  Future<void> handleBackAttempt(bool didPop) async {
    if (didPop || widget.blockBackWhileLoading || isConfirmingBack) return;

    if (!widget.showBackDialog) {
      performBack();
      return;
    }

    isConfirmingBack = true;
    bool? shouldPop;

    try {
      shouldPop = await showBackConfirmationDialog(
        context: context,
      );
    } finally {
      isConfirmingBack = false;
    }

    if (!mounted || shouldPop != true || widget.blockBackWhileLoading) return;

    performBack();
  }

  void performBack() {
    if (widget.specialBackFunction
        case final VoidCallback specialBackFunction) {
      specialBackFunction();
      return;
    }

    final GoRouter? router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
      return;
    }

    final NavigatorState navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        handleBackAttempt(didPop);
      },
      child: widget.child,
    );
  }
}
