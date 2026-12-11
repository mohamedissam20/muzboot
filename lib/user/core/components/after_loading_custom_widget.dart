import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AfterLoadingCustomWidget<C extends StateStreamable<S>, S>
    extends StatelessWidget {
  final bool Function(S state) isLoading;
  final String? Function(S state) failureMessage;
  final VoidCallback refreshFunction;
  final Widget Function(BuildContext context, S state) builder;
  final String loadingLabel;
  final String retryLabel;

  const AfterLoadingCustomWidget({
    super.key,
    required this.isLoading,
    required this.failureMessage,
    required this.refreshFunction,
    required this.builder,
    this.loadingLabel = 'Loading content',
    this.retryLabel = 'Try again',
  });

  @override
  Widget build(BuildContext navigationContext) {
    return BlocSelector<C, S, S>(
      selector: (S state) => state,
      builder: (BuildContext context, S state) {
        if (isLoading(state)) {
          return Center(
            child: CircularProgressIndicator(semanticsLabel: loadingLabel),
          );
        }

        if (failureMessage(state) case final String message) {
          final ColorScheme colors = Theme.of(context).colorScheme;

          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  OutlinedButton.icon(
                    onPressed: refreshFunction,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(retryLabel),
                  ),
                ],
              ),
            ),
          );
        }

        return builder(context, state);
      },
    );
  }
}
