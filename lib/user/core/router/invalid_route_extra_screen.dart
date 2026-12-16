import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../modules/authentication/core/routes/authentication_route_paths.dart';
import '../utils/app_constants.dart';
import '../utils/dialog.dart';

class InvalidRouteExtraScreen extends StatefulWidget {
  const InvalidRouteExtraScreen({super.key});

  @override
  State<InvalidRouteExtraScreen> createState() =>
      InvalidRouteExtraScreenState();
}

class InvalidRouteExtraScreenState extends State<InvalidRouteExtraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration frameDuration) {
      showInvalidSessionDialog();
    });
  }

  Future<void> showInvalidSessionDialog() async {
    if (!mounted) return;

    await showAppJustOkDialog(
      context: context,
      title: 'Session information unavailable',
      content: 'We could not verify the account information required to open this page. Please sign in again to continue.',
      okText: 'Continue',
      type: DialogType.error,
    );

    await AppConstants.appCubit.logout();
    if (!mounted) return;
    GoRouter.of(context).go(AuthenticationRoutePaths.registerScreen);
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
