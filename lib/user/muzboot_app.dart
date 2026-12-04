import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_theme.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';

class MuzbootApp extends StatefulWidget {
  final AccountAccessCubit accountAccessCubit;
  final bool initialIsDarkTheme;

  const MuzbootApp({
    super.key,
    required this.accountAccessCubit,
    required this.initialIsDarkTheme,
  });

  @override
  State<MuzbootApp> createState() => MuzbootAppState();
}

class MuzbootAppState extends State<MuzbootApp> {
  late final AuthRouterRefreshListenable refreshListenable;

  @override
  void initState() {
    super.initState();
    refreshListenable = AuthRouterRefreshListenable(
      accountAccessCubit: widget.accountAccessCubit,
    );
    unawaited(widget.accountAccessCubit.restoreAccount());
  }

  @override
  void dispose() {
    Routes.disposeRouter();
    refreshListenable.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(384.0, 805.3),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? child) {
        return BlocProvider<AccountAccessCubit>.value(
          value: widget.accountAccessCubit,
          child: ValueListenableBuilder<int>(
            valueListenable: Routes.session,
            builder: (BuildContext context, int sessionId, Widget? child) {
              return MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: AppThemes.lightTheme,
                darkTheme: AppThemes.darkTheme,
                themeMode: widget.initialIsDarkTheme
                    ? ThemeMode.dark
                    : ThemeMode.light,
                routerConfig: Routes.createRouter(
                  sessionId,
                  accountAccessCubit: widget.accountAccessCubit,
                  refreshListenable: refreshListenable,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
