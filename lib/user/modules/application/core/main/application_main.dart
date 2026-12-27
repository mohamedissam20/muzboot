import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/failures/session_failures.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/utils/dialog.dart';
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
          listenerContext.go(
            ApplicationRoutePaths.destinationForUser(state.user),
            extra: ApplicationEntry.forUser(state.user),
          );
          applicationCubit.completeSessionRecoveryNavigation();
        }
      },
      child: Column(
        children: <Widget>[
          Expanded(
            child: AfterLoadingCustomWidget<ApplicationCubit, ApplicationStates>(
              isLoading: (ApplicationStates state) => state.isLoadingUserProfile || state.isRestoringSession,
              loadingTitle: (ApplicationStates state) => state.isRestoringSession ? 'Restoring your session' : 'Loading your profile',
              loadingMessage: (ApplicationStates state) => state.isRestoringSession ? 'We’re reconnecting to your account.' : 'We’re getting your account ready.',
              failureTitle: (ApplicationStates state) => state.sessionRecoveryFailure != null ? 'Couldn’t restore your session' : 'Couldn’t load your profile',
              failureMessage: (ApplicationStates state) => state.sessionRecoveryFailure?.message ?? state.userProfileFailure?.message,
              isRetryEnabled: (ApplicationStates state) => !state.isLoggingOut,
              refreshFunction: () {
                unawaited(applicationCubit.state.sessionRecoveryFailure != null ? applicationCubit.restoreSession() : applicationCubit.loadUserProfile());
              },
              builder: (BuildContext builderContext, ApplicationStates state) => child,
            ),
          ),
          BlocSelector<ApplicationCubit, ApplicationStates, ({bool hasFailure, bool isLoggingOut})>(
            selector: (ApplicationStates state) => (
              hasFailure: state.sessionRecoveryFailure != null || state.userProfileFailure != null,
              isLoggingOut: state.isLoggingOut,
            ),
            builder: (BuildContext footerContext, ({bool hasFailure, bool isLoggingOut}) state) {
              if (!state.hasFailure) return const SizedBox.shrink();

              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: state.isLoggingOut
                              ? null
                              : () => unawaited(
                                  applicationCubit.logout(
                                    revokeRemoteSession: applicationCubit.state.sessionRecoveryFailure == null,
                                  ),
                                ),
                          icon: state.isLoggingOut
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.logout_rounded),
                          label: Text(state.isLoggingOut ? 'Logging out…' : 'Log out'),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
