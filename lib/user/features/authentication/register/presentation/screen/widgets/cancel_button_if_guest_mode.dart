import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/utils/color_manager.dart';
import '../../controller/register_cubit.dart';
import '../../controller/register_states.dart';

List<Widget>? cancelButtonIfGuestMode({
  required bool isGuestMode,
  required BuildContext navigationContext,
}) {
  if (isGuestMode) {
    return [
      BlocSelector<RegisterCubit, RegisterStates, bool>(
        selector: (RegisterStates state) => state.startLoading,
        builder: (_, bool isLoading) => IconButton(
          onPressed: isLoading
              ? null
              : () {
                  navigationContext.pop();
                },
          padding: EdgeInsetsDirectional.zero,
          icon: Icon(
            Icons.cancel_outlined,
            size: 24.r,
            color: isLoading
                ? ColorManager.grey(context: navigationContext)
                : ColorManager.appMainColor(context: navigationContext),
          ),
        ),
      ),
    ];
  }
  return null;
}
