import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:flutter/material.dart';
import '../shared/Themes/color_manager.dart';
import '../shared/Themes/text_styles.dart';
import '../shared/themes/app_theme.dart';
import 'core/app_cubit/presentation/controller/app_cubit.dart';
import 'core/app_cubit/presentation/controller/app_states.dart';
import '../shared/bloc_observer.dart';
import 'core/constants.dart';
import 'core/routes.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await user_di.init();
  Bloc.observer = MyBlocObserver();
  runApp(const UserApp());
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});
  @override
  Widget build(BuildContext _) {
    return ScreenUtilInit(
      designSize: const Size(384.0, 805.3),
      minTextAdapt: true,
      builder: (_, __) {
        return BlocProvider.value(
          value: Constants.appCubit,
          child: BlocSelector<AppCubit, AppStates, bool>(
            selector: (AppStates state) => state.isDarkTheme,
            builder: (_, isDarkTheme) {
              return ValueListenableBuilder<int>(
                valueListenable: Routes.session,
                builder: (_,sessionId,__) {
                  return MaterialApp.router(
                    key: ValueKey(sessionId),
                    debugShowCheckedModeBanner: false,
                    theme: AppThemes.lightTheme,
                    darkTheme: AppThemes.darkTheme,
                    themeMode: isDarkTheme ? ThemeMode.dark : ThemeMode.light,
                    routerConfig: Routes.createRouter(sessionId),

                    builder: (_,child) {
                      return BlocListener<AppCubit, AppStates>(
                        listener: (context, state) {
                          if (state is TokenFailedState) {
                            final navContext = rootNavigatorKey.currentContext;
                            if (navContext == null) return;
                            showDialog(
                              barrierDismissible: false,
                              context: navContext,
                              builder: (dialogContext) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                backgroundColor: ColorManager.themeSameColor(
                                  context: dialogContext,
                                ),
                                title: Text(
                                  'WARNING',
                                  style: TextStyles.font24Bold(
                                    context: dialogContext,
                                  ),
                                ),
                                content: Text(
                                  "UnAuthorized token:\nlogout",
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyles.font20Regular(
                                    context: dialogContext,
                                  ),
                                ),
                                actions: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pop(dialogContext);
                                    },
                                    child: Text(
                                      'ok',
                                      style: TextStyles
                                          .font20Bold(context: dialogContext)
                                          .copyWith(color: Colors.green),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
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





