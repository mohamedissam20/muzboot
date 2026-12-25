import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';

class ApplicationMain extends StatelessWidget {
  final Widget child;

  const ApplicationMain({required this.child, super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<ApplicationCubit, ApplicationStates>(
        listener: (BuildContext listenerContext, ApplicationStates state) {
          if (state is ApplicationLogoutFailureState) {
            showToast(
              text: state.failure.message,
              state: ToastStates.error,
              context: listenerContext,
            );
            return;
          }

          if (state is NavigateToAuthenticationAfterLogout) {
            RouteSessionResetManager.resetTo(
              state.logoutResult.wasRememberMe
                  ? AuthenticationRoutePaths.rememberMeScreen
                  : AuthenticationRoutePaths.registerScreen,
            );
          }
        },
        child: child,
      );
}
