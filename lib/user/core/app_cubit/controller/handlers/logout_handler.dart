import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../app_cubit.dart';

class LogoutHandler {
  final AppCubit _cubit;

  LogoutHandler(this._cubit);

  Future<void> logout() async {
    _cubit.clearAppData();

    await AppConstants.cacheHelper.removeData(
      key: AppConstants.cacheHelper.isLoggedIn,
    );

    final remindMeKey = await AppConstants.secureStorageHelper.getData(
      key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
    );

    if (remindMeKey.isLeft()) {
      await AppConstants.secureStorageHelper.removeData(
        key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
      );
      Routes.resetTo(Routes.registerScreen);
    } else {
      Routes.resetTo(Routes.remindMeScreen);
    }
  }
}
