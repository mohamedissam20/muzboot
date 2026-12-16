import 'package:material_ui/material_ui.dart';

import '../../modules/authentication/core/routes/authentication_route_paths.dart';
import 'route_session_reset_manager.dart';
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

    final String? logoutRoute = await AppConstants.appCubit.logout(
      forceAuthenticationOnFailure: true,
    );
    if (!mounted) return;
    RouteSessionResetManager.resetTo(
      logoutRoute ?? AuthenticationRoutePaths.registerScreen,
    );
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
