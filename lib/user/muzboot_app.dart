import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'core/utils/color_manager.dart';
import 'core/utils/text_styles.dart';
import 'core/utils/app_theme.dart';
import 'core/features/app_cubit/controller/app_cubit.dart';
import 'core/features/app_cubit/controller/app_states.dart';
import 'core/router/routes.dart';

class MuzbootApp extends StatelessWidget {
  const MuzbootApp({super.key});

  void Function(BuildContext, AppStates) _listenerBuilder(BuildContext context, AppStates state) {
    return  (context, state) {
      if (state is TokenFailedState) {
        final navContext = rootNavigatorKey.currentContext;
        if (navContext == null) return;
        showDialog(
          barrierDismissible: false,
          context: navContext,
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
            backgroundColor: ColorManager.themeSameColor(context: dialogContext),
            title: Text('WARNING', style: TextStyles.font24Bold(context: dialogContext)),
            content: Text(
              "UnAuthorized token:\nlogout",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.font20Regular(context: dialogContext),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(dialogContext);
                },
                child: Text(
                  'ok',
                  style: TextStyles.font20Bold(context: dialogContext).copyWith(color: Colors.green),
                ),
              ),
            ],
          ),
        );
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(384.0, 805.3),
      minTextAdapt: true,
      builder: (_, __) {
        return BlocProvider.value(
          value: AppConstants.appCubit,
          child: BlocSelector<AppCubit, AppStates, bool>(
            selector: (AppStates state) => state.isDarkTheme,
            builder: (_, isDarkTheme) {
              return ValueListenableBuilder<int>(
                valueListenable: Routes.session,
                builder: (_, sessionId, __) {
                  return MaterialApp.router(
                    key: ValueKey(sessionId),
                    debugShowCheckedModeBanner: false,
                    theme: AppThemes.lightTheme,
                    darkTheme: AppThemes.darkTheme,
                    themeMode: isDarkTheme ? ThemeMode.dark : ThemeMode.light,
                    routerConfig: Routes.createRouter(sessionId),
                    builder: (_, child) {
                      return BlocListener<AppCubit, AppStates>(
                        listener: _listenerBuilder,
                        child: child!,
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}