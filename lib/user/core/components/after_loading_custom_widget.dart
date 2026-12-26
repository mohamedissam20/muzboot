import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AfterLoadingCustomWidget<C extends StateStreamable<S>, S> extends StatelessWidget {
  final bool Function(S state) isLoading;
  final String? Function(S state) failureMessage;
  final VoidCallback refreshFunction;
  final Widget Function(BuildContext context, S state) builder;
  final Widget Function(BuildContext context, S state)? loadingBuilder;
  final Widget Function(BuildContext context, S state, String message)? failureBuilder;
  final String loadingLabel;
  final String retryLabel;

  const AfterLoadingCustomWidget({super.key, required this.isLoading, required this.failureMessage, required this.refreshFunction, required this.builder, this.loadingBuilder, this.failureBuilder, this.loadingLabel = 'Loading content', this.retryLabel = 'Try again'});

  @override
  Widget build(BuildContext navigationContext) {
    return BlocSelector<C, S, S>(
      selector: (S state) => state,
      builder: (BuildContext context, S state) {
        if (isLoading(state)) {
          return loadingBuilder?.call(context, state) ??
              Material(
                child: Center(child: CircularProgressIndicator(semanticsLabel: loadingLabel)),
              );
        }

        if (failureMessage(state) case final String message) {
          if (failureBuilder != null) return failureBuilder!(context, state, message);
          final ColorScheme colors = Theme.of(context).colorScheme;

          return Material(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    OutlinedButton.icon(onPressed: refreshFunction, icon: const Icon(Icons.refresh_rounded), label: Text(retryLabel)),
                  ],
                ),
              ),
            ),
          );
        }

        return builder(context, state);
      },
    );
  }
}
