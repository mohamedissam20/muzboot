import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:shopping/user/features/authentication/presentation/splash/feature_dependency_injection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/muzboot_app.dart';
import 'core/utils/bloc_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await user_di.init();
  await initializeSplashVideoPlayer(serviceLocator: user_di.sl);
  Bloc.observer = MyBlocObserver();
  runApp(const UserApp());
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});
  @override
  Widget build(_) => const MuzbootApp();
}
