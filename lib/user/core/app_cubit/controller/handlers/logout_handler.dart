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

    final remindMeKey = AppConstants.cacheHelper.getData(
      key: AppConstants.cacheHelper.remindMe,
    );

    if (remindMeKey.isLeft()) {
      await AppConstants.secureStorageHelper.removeData(
        key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
      );
      Routes.resetTo(Routes.registerScreen);
    } else {
      final data = remindMeKey.getOrElse(() => throw Exception());
      if (data != null) {
        Routes.resetTo(Routes.remindMeScreen);
      } else {
        await AppConstants.secureStorageHelper.removeData(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
        );
        Routes.resetTo(Routes.registerScreen);
      }
    }
  }
}
