import 'package:material_ui/material_ui.dart';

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
      shouldPop = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          final ColorScheme colors = Theme.of(dialogContext).colorScheme;

          return AlertDialog(
            icon: Icon(Icons.warning_amber_rounded, color: colors.tertiary),
            title: const Text('Back'),
            content: const Text('Are you sure you want to go back?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('No'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Yes'),
              ),
            ],
          );
        },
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
