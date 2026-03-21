import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/shared/Themes/fonts_weight_helper.dart';

class AppThemes {

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFaf84fa),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Colors.white,
    primaryColor: const Color(0xFFaf84fa),

    appBarTheme: AppBarTheme(
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 56.h,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeightHelper.semiBold,
        color: const Color(0xFFaf84fa),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFc9b8e6),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    primaryColor: const Color(0xFFc9b8e6),

    appBarTheme: AppBarTheme(
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      backgroundColor: const Color(0xFF121212),
      foregroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 56.h,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeightHelper.semiBold,
        color: const Color(0xFFc9b8e6),
      ),
    ),

  );
}
