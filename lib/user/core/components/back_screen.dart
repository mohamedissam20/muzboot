import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/utils/handle_back.dart';

class BackScreen extends StatelessWidget {
  final bool blockBackWhileLoading;
  final bool showBackDialog;
  final Function()? specialBackFunction;
  final Widget child;

  const BackScreen({
    super.key,
    required this.showBackDialog,
    required this.blockBackWhileLoading,
    required this.child,
    this.specialBackFunction,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || blockBackWhileLoading) return;
        await handleBack(
          navigationContext: context,
          specialBackFunction: specialBackFunction,
          showBackDialog: showBackDialog,
        );
      },
      child: child,
    );
  }
}
