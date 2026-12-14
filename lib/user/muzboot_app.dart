import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import 'core/app_cubit/controller/app_cubit.dart';
import 'core/app_cubit/controller/app_states.dart';
import 'core/utils/app_theme.dart';
import 'core/utils/dialog.dart';
import 'core/router/routes.dart';
import 'core/router/route_session_reset_manager.dart';

class MuzbootApp extends StatelessWidget {
  const MuzbootApp({super.key});

  void _listener(BuildContext context, AppStates state) {
    if (state is TokenFailedState) {
      final navContext = rootNavigatorKey.currentContext;
      if (navContext == null) return;

      showAppJustOkDialog(
        context: navContext,
        title: 'Session expired',
        content: state.failure.message,
        type: DialogType.error,
        onOk: () async {
          final String? logoutRoute = await AppConstants.appCubit.logout();
          if (logoutRoute == null) return;
          Routes.resetTo(logoutRoute);
        },
      );
    }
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
                valueListenable: RouteSessionResetManager.session,
                builder: (_, sessionId, __) {
                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: RouteSessionResetTransitionHost(
                      child: BlocListener<AppCubit, AppStates>(
                        listener: _listener,
                        child: MaterialApp.router(
                          key: ValueKey(sessionId),
                          debugShowCheckedModeBanner: false,
                          theme: AppThemes.lightTheme,
                          darkTheme: AppThemes.darkTheme,
                          themeMode: isDarkTheme
                              ? ThemeMode.dark
                              : ThemeMode.light,
                          routerConfig: Routes.createRouter(sessionId),
                        ),
                      ),
                    ),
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
