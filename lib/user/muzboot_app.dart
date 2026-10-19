import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/conversations/data/services/user_presence_manager.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:shopping/user/core/utils/app_constants.dart';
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
  late final UserPresenceManager _presenceManager = user_di
      .sl<UserPresenceManager>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _presenceManager.setForeground(
      lifecycleState == null || lifecycleState == AppLifecycleState.resumed,
    );
    _presenceManager.setUserId(AppConstants.user?.id);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _presenceManager.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _presenceManager.dispose();
    super.dispose();
  }

  void _listener(BuildContext context, AppStates state) {
    _presenceManager.setUserId(AppConstants.user?.id);

    if (state is TokenFailedState) {
      final navContext = rootNavigatorKey.currentContext;
      if (navContext == null) return;

      showAppJustOkDialog(
        context: navContext,
        title: 'WARNING',
        content: 'UnAuthorized token:\nlogout',
        type: DialogType.warning,
        onOk: () => AppConstants.appCubit.logout(),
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
