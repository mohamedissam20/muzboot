import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/utils/color_manager.dart';
import '../../../shared/utils/text_styles.dart';
import '../../../shared/app_constants.dart';

class AfterLoadingCustomWidget<C extends StateStreamable<S>, S>
    extends StatelessWidget {
  final LoadingState Function(S state) selector;
  final Function() refreshFunction;
  final Widget Function(BuildContext context) builder;

  const AfterLoadingCustomWidget({
    super.key,
    required this.selector,
    required this.refreshFunction,
    required this.builder,
  });

  @override
  Widget build(BuildContext navigationContext) {
    return BlocSelector<C, S, LoadingState>(
      selector: selector,
      builder: (BuildContext context, LoadingState loadingState) {
        if (loadingState is Loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (loadingState is SuccessfulLoading) {
          return builder(context);
        } else if (loadingState is FailureLoading) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loadingState.message,
                  style: TextStyles.font14Regular(context: context),
                  textAlign: TextAlign.center,
                ),
                GestureDetector(
                  onTap: refreshFunction,
                  child: Icon(
                    Icons.refresh,
                    size: 20.r,
                    color: ColorManager.themeReverseColor(context: context),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
