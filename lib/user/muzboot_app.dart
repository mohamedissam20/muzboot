import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/splash/feature.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'core/utils/app_theme.dart';
import 'core/utils/dialog.dart';
import 'core/app_cubit/controller/app_cubit.dart';
import 'core/app_cubit/controller/app_states.dart';
import 'core/router/routes.dart';

class MuzbootApp extends StatefulWidget {
  const MuzbootApp({super.key});

  @override
  State<MuzbootApp> createState() => _MuzbootAppState();
}

class _MuzbootAppState extends State<MuzbootApp> with WidgetsBindingObserver {
  late final AppCubit _appCubit = AppConstants.appCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    unawaited(
      _appCubit.setPresenceForeground(
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed,
      ),
    );
    unawaited(_appCubit.setPresenceUserId(AppConstants.user?.id));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      _appCubit.setPresenceForeground(state == AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_appCubit.setPresenceForeground(false));
    unawaited(disposeSplashVideoPlayer(serviceLocator: user_di.sl));
    super.dispose();
  }

  void _listener(BuildContext context, AppStates state) {
    unawaited(_appCubit.setPresenceUserId(AppConstants.user?.id));

    if (state is TokenFailedState) {
      final navContext = rootNavigatorKey.currentContext;
      if (navContext == null) return;

      showAppJustOkDialog(
        context: navContext,
        title: 'WARNING',
        content: 'UnAuthorized token:\nlogout',
        type: DialogType.warning,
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
                        listener: _listener,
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
