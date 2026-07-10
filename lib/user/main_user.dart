import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:flutter/material.dart';
import 'package:shopping/user/muzboot_app.dart';
import 'core/utils/bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await user_di.init();
  await AppConstants.initializeGlobalVideoController();
  Bloc.observer = MyBlocObserver();
  runApp(const UserApp());
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});
  @override
  Widget build(_) => const MuzbootApp();
}
