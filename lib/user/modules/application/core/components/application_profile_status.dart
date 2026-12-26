import 'package:material_ui/material_ui.dart';

class ApplicationProfileStatus extends StatelessWidget {
  final String? failureMessage;
  final bool isLoggingOut;
  final bool isRestoringSession;
  final VoidCallback? onRetry;
  final VoidCallback? onLogout;

  const ApplicationProfileStatus.loading({
    super.key,
    this.isRestoringSession = false,
  }) : failureMessage = null,
       isLoggingOut = false,
       onRetry = null,
       onLogout = null;

  const ApplicationProfileStatus.failure({
    super.key,
    required this.failureMessage,
    required this.isLoggingOut,
    this.isRestoringSession = false,
    required this.onRetry,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isFailure = failureMessage != null;

    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight > 48
                    ? constraints.maxHeight - 48
                    : 0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      border: Border.all(color: colors.outlineVariant),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: CircleAvatar(
                              radius: 32,
                              backgroundColor: isFailure
                                  ? colors.errorContainer
                                  : colors.primaryContainer,
                              foregroundColor: isFailure
                                  ? colors.onErrorContainer
                                  : colors.onPrimaryContainer,
                              child: Icon(
                                isFailure
                                    ? Icons.cloud_off_rounded
                                    : Icons.manage_accounts_rounded,
                                size: 32,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              isRestoringSession
                                  ? (isFailure
                                        ? 'Couldn’t restore your session'
                                        : 'Restoring your session')
                                  : (isFailure
                                        ? 'Couldn’t load your profile'
                                        : 'Loading your profile'),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isFailure
                                ? failureMessage!
                                : (isRestoringSession
                                      ? 'We’re reconnecting to your account.'
                                      : 'We’re getting your account ready.'),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (!isFailure)
                            LinearProgressIndicator(
                              semanticsLabel: isRestoringSession
                                  ? 'Restoring your session'
                                  : 'Loading your profile',
                            )
                          else ...<Widget>[
                            FilledButton.icon(
                              onPressed: isLoggingOut ? null : onRetry,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Try again'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: isLoggingOut ? null : onLogout,
                              icon: isLoggingOut
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.logout_rounded),
                              label: Text(
                                isLoggingOut ? 'Logging out…' : 'Log out',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
