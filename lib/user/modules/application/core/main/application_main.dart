import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/dialog.dart';
import 'package:shopping/user/modules/application/core/components/application_profile_status.dart';
import 'package:shopping/user/modules/application/core/controller/application_cubit.dart';
import 'package:shopping/user/modules/application/core/controller/application_states.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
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
        } else if (state is NavigateAfterSessionRecovery) {
          RouteSessionResetManager.resetTo(ApplicationRoutePaths.destinationForUser(state.user), extra: ApplicationEntry.forUser(state.user));
        }
      },
      child: AfterLoadingCustomWidget<ApplicationCubit, ApplicationStates>(
        isLoading: (ApplicationStates state) => state.isLoadingUserProfile || state.isRestoringSession,
        failureMessage: (ApplicationStates state) => state.sessionRecoveryFailure?.message ?? state.userProfileFailure?.message,
        refreshFunction: () {
          unawaited(applicationCubit.applicationEntry is SessionRecoveryApplicationEntry ? applicationCubit.restoreSession() : applicationCubit.loadUserProfile());
        },
        loadingBuilder: (BuildContext context, ApplicationStates state) {
          return Material(child: ApplicationProfileStatus.loading(isRestoringSession: applicationCubit.applicationEntry is SessionRecoveryApplicationEntry));
        },
        failureBuilder: (BuildContext context, ApplicationStates state, String message) {
          return Material(
            child: ApplicationProfileStatus.failure(
              failureMessage: message,
              isLoggingOut: state.isLoggingOut,
              isRestoringSession: applicationCubit.applicationEntry is SessionRecoveryApplicationEntry,
              onRetry: () => unawaited(applicationCubit.applicationEntry is SessionRecoveryApplicationEntry ? applicationCubit.restoreSession() : applicationCubit.loadUserProfile()),
              onLogout: () => unawaited(applicationCubit.logout(revokeRemoteSession: applicationCubit.applicationEntry is! SessionRecoveryApplicationEntry)),
            ),
          );
        },
        builder: (BuildContext builderContext, ApplicationStates state) => child,
      ),
    );
  }
}
