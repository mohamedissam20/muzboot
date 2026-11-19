import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class AppThemes {
  static const Color _brandSeed = Color(0xFF6750D8);

  static ColorScheme _colorScheme(Brightness brightness) {
    final generated = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );

    if (brightness == Brightness.light) {
      return generated.copyWith(
        primary: const Color(0xFF6247D4),
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFECE7FF),
        onPrimaryContainer: const Color(0xFF21134F),
        secondary: const Color(0xFF147F72),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFE0F3EF),
        onSecondaryContainer: const Color(0xFF103D37),
        tertiary: const Color(0xFFAD681B),
        tertiaryContainer: const Color(0xFFFFE8C8),
        onTertiaryContainer: const Color(0xFF39220A),
        surface: const Color(0xFFFAF9FE),
        onSurface: const Color(0xFF1D1A27),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFF4F1FB),
        surfaceContainer: const Color(0xFFEFEAF7),
        surfaceContainerHigh: const Color(0xFFE9E4F2),
        outline: const Color(0xFF777380),
        outlineVariant: const Color(0xFFDDD9E7),
        error: const Color(0xFFB3261E),
      );
    }

    return generated.copyWith(
      primary: const Color(0xFFC4B6FF),
      onPrimary: const Color(0xFF2E2363),
      primaryContainer: const Color(0xFF433776),
      onPrimaryContainer: const Color(0xFFF0EAFF),
      secondary: const Color(0xFF82D8CA),
      onSecondary: const Color(0xFF003731),
      secondaryContainer: const Color(0xFF164C45),
      onSecondaryContainer: const Color(0xFFBCEDE4),
      tertiary: const Color(0xFFFFCB8A),
      tertiaryContainer: const Color(0xFF5D411F),
      onTertiaryContainer: const Color(0xFFFFDDB1),
      surface: const Color(0xFF121118),
      onSurface: const Color(0xFFF2EFF8),
      surfaceContainerLowest: const Color(0xFF0E0D13),
      surfaceContainerLow: const Color(0xFF1C1A24),
      surfaceContainer: const Color(0xFF24212D),
      surfaceContainerHigh: const Color(0xFF2D2937),
      outline: const Color(0xFF928D9C),
      outlineVariant: const Color(0xFF45414F),
      error: const Color(0xFFFFB4AB),
    );
  }

  static ThemeData _theme(Brightness brightness) {
    final colors = _colorScheme(brightness);
    final textTheme = Typography.material2021().black.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    final radius = BorderRadius.circular(16);
    final inputBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colors.outlineVariant),
    );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      primaryColor: colors.primary,
      textTheme: textTheme.copyWith(
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
        systemOverlayStyle: brightness == Brightness.light
            ? const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              )
            : const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 16,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.primary, width: 1.7),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error, width: 1.7),
        ),
        prefixIconColor: colors.onSurfaceVariant,
        suffixIconColor: colors.onSurfaceVariant,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: colors.error,
          height: 1.25,
          fontWeight: FontWeight.w500,
        ),
        errorMaxLines: 2,
        helperMaxLines: 2,
        floatingLabelStyle: TextStyle(color: colors.primary),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: 0.22),
        selectionHandleColor: colors.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: BorderSide(color: colors.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: colors.outline, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colors.primary
              : Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colors.onPrimary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        circularTrackColor: colors.primaryContainer,
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 24,
      ),
    );
  }

  static final ThemeData lightTheme = _theme(Brightness.light);
  static final ThemeData darkTheme = _theme(Brightness.dark);
}
