import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AfterLoadingCustomWidget<C extends StateStreamable<S>, S>
    extends StatelessWidget {
  final bool Function(S state) isLoading;
  final String Function(S state) loadingTitle;
  final String Function(S state) loadingMessage;
  final String? Function(S state) failureMessage;
  final String Function(S state) failureTitle;
  final bool Function(S state)? isRetryEnabled;
  final VoidCallback refreshFunction;
  final Widget Function(BuildContext context, S state) builder;
  final String retryLabel;

  const AfterLoadingCustomWidget({
    super.key,
    required this.isLoading,
    required this.loadingTitle,
    required this.loadingMessage,
    required this.failureMessage,
    required this.failureTitle,
    required this.refreshFunction,
    required this.builder,
    this.isRetryEnabled,
    this.retryLabel = 'Try again',
  });

  @override
  Widget build(BuildContext navigationContext) {
    Widget buildStatusCard({
      required BuildContext context,
      required String title,
      required String message,
      required bool isFailure,
      bool canRetry = true,
    }) {
      final ThemeData theme = Theme.of(context);
      final ColorScheme colors = theme.colorScheme;

      return Material(
        child: SafeArea(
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
                                  title,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: colors.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                message,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 24),
                              if (isFailure)
                                FilledButton.icon(
                                  onPressed: canRetry ? refreshFunction : null,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: Text(retryLabel),
                                )
                              else
                                LinearProgressIndicator(
                                  semanticsLabel: title,
                                ),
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
        ),
      );
    }

    return BlocSelector<C, S, S>(
      selector: (S state) => state,
      builder: (BuildContext context, S state) {
        if (isLoading(state)) {
          return buildStatusCard(
            context: context,
            title: loadingTitle(state),
            message: loadingMessage(state),
            isFailure: false,
          );
        }

        if (failureMessage(state) case final String message) {
          return buildStatusCard(
            context: context,
            title: failureTitle(state),
            message: message,
            isFailure: true,
            canRetry: isRetryEnabled?.call(state) ?? true,
          );
        }

        return builder(context, state);
      },
    );
  }
}
