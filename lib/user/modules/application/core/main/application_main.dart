import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';

class ApplicationMain extends StatelessWidget {
  final Widget child;

  const ApplicationMain({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final ApplicationCubit applicationCubit = context.read<ApplicationCubit>();
    return BlocListener<ApplicationCubit, ApplicationStates>(
      listener: (BuildContext listenerContext, ApplicationStates state) {
        if (state is ApplicationAccessTerminated) {
          final ApplicationCubit applicationCubit = listenerContext.read<ApplicationCubit>();
          unawaited(
            showAppJustOkDialog(
              context: listenerContext,
              title: state.failure is AccountAccessTerminatedFailure ? 'Account access ended' : 'Session expired',
              content: state.failure.message,
              type: DialogType.error,
              onOk: () {
                unawaited(applicationCubit.logout(revokeRemoteSession: false));
              },
            ),
          );
          return;
        }

        if (state is NavigateToAuthenticationAfterLogout) {
          RouteSessionResetManager.resetTo(state.logoutResult.wasRememberMe ? AuthenticationRoutePaths.rememberMeScreen : AuthenticationRoutePaths.registerScreen);
        }
      },
      child: AfterLoadingCustomWidget<ApplicationCubit, ApplicationStates>(
        isLoading: (ApplicationStates state) => state.isLoadingUserProfile,
        failureMessage: (ApplicationStates state) => state.userProfileFailure?.message,
        refreshFunction: () {
          unawaited(applicationCubit.loadUserProfile());
        },
        builder: (BuildContext builderContext, ApplicationStates state) => child,
      ),
    );
  }
}
