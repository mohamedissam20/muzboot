part of '../app_cubit.dart';

extension BrightnessToggle on AppCubit{
  void brightnessToggle() async {
    emit(state.copyWith(isDarkTheme: !state.isDarkTheme));
    AppConstants.cacheHelper.saveData(key: 'dark', value: !state.isDarkTheme);
  }
}