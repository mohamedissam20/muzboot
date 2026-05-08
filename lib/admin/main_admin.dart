import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/admin/injection_container.dart' as admin_di;
import 'package:shopping/user/core/router/routes.dart';
import '../user/core/utils/bloc_observer.dart';
import '../user/core/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await admin_di.init();
  Bloc.observer = MyBlocObserver();
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext navigationContext) {
    return ScreenUtilInit(
      designSize: const Size(384.0, 805.3),
      minTextAdapt: true,
      builder: (_, __) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppThemes.lightTheme,
          // routerConfig: Routes.router,
        );
      },
    );
  }
}
