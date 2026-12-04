import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/muzboot_app.dart';

import 'core/utils/bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bool initialIsDarkTheme = await user_di.initSupabaseAuth();
  await user_di.initializeAccountAccessSplashVideo();
  Bloc.observer = MyBlocObserver();
  runApp(
    UserApp(
      accountAccessCubit: user_di.sl<AccountAccessCubit>(),
      initialIsDarkTheme: initialIsDarkTheme,
    ),
  );
}

class UserApp extends StatelessWidget {
  final AccountAccessCubit accountAccessCubit;
  final bool initialIsDarkTheme;

  const UserApp({
    super.key,
    required this.accountAccessCubit,
    required this.initialIsDarkTheme,
  });
  @override
  Widget build(BuildContext context) => MuzbootApp(
    accountAccessCubit: accountAccessCubit,
    initialIsDarkTheme: initialIsDarkTheme,
  );
}
