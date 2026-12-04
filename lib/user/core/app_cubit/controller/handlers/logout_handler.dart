import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/core/router/routes.dart';

import '../app_cubit.dart';

class LogoutHandler {
  final AppCubit cubit;
  final AccountAccessCubit accountAccessCubit;

  LogoutHandler(this.cubit, {required this.accountAccessCubit});

  Future<String?> logout() async {
    await accountAccessCubit.signOut();
    final AccountAccessState accessState = accountAccessCubit.state;
    if (accessState.status == AccountAccessStatus.failure) return null;
    if (accessState.status != AccountAccessStatus.signedOut) return null;
    cubit.clearAppData();

    return Routes.authenticationScreen;
  }
}
