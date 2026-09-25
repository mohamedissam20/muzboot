part of '../app_cubit.dart';

extension BrightnessToggle on AppCubit{
  // نلو عايز تتعامل مع variables....اعملها declaration في ال cubit نفسه الاول
  void brightnessToggle() async {
    final bool isTheThemeNowDark = state.isDarkTheme;
    emit(state.copyWith(isDarkTheme: !isTheThemeNowDark));
    AppConstants.cacheHelper.saveData(key: 'dark', value: !isTheThemeNowDark);
  }
}