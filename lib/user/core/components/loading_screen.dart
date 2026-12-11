import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/loading_dialog.dart';

class LoadingScreen extends StatelessWidget {
  final bool startLoading;
  final Widget child;
  final String loadingMessage;

  const LoadingScreen({
    super.key,
    required this.startLoading,
    required this.child,
    this.loadingMessage = 'Please wait…',
  });

  @override
  Widget build(BuildContext context) {
    if (!startLoading) return child;

    final ColorScheme colors = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: true,
          child: AbsorbPointer(absorbing: true, child: child),
        ),
        ModalBarrier(
          color: colors.scrim.withValues(alpha: 0.42),
          dismissible: false,
          semanticsLabel: loadingMessage,
        ),
        Center(child: LoadingDialog(message: loadingMessage)),
      ],
    );
  }
}
