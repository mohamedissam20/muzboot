import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/loading_dialog.dart';

class LoadingScreen extends StatelessWidget {
  final bool startLoading;
  final Widget child;
  const LoadingScreen({
    super.key,
    required this.startLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return startLoading
        ? Stack(
            children: [
              child,
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black45,
                child: LoadingDialog(),
              ),
            ],
          )
        : child;
  }
}
