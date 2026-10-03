import 'package:shopping/user/core/utils/app_constants.dart';
import '../app_cubit.dart';

class ThemeHandler {
  final AppCubit _cubit;

  ThemeHandler(this._cubit);

  void brightnessToggle() {
    final bool isTheThemeNowDark = _cubit.state.isDarkTheme;
    _cubit.emit(_cubit.state.copyWith(isDarkTheme: !isTheThemeNowDark));
    AppConstants.cacheHelper.saveData(key: 'dark', value: !isTheThemeNowDark);
  }
}
