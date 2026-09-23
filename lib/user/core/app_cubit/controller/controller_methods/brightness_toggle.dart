part of '../app_cubit.dart';

extension BrightnessToggle on AppCubit{
  // نلو عايز تتعامل مع variables....اعملها declaration في ال cubit نفسه الاول
  void brightnessToggle() async {
    emit(state.copyWith(isDarkTheme: !state.isDarkTheme));
    AppConstants.cacheHelper.saveData(key: 'dark', value: !state.isDarkTheme);
  }
}