import 'package:material_ui/material_ui.dart';

class ColorManager {
  static Color appMainColor({required BuildContext context}) =>
      Theme.of(context).colorScheme.primary;

  static Color appMainColorReverse({required BuildContext context}) =>
      Theme.of(context).colorScheme.primaryContainer;

  static Color grey({required BuildContext context}) =>
      Theme.of(context).colorScheme.outlineVariant;

  static Color error({required BuildContext context}) =>
      Theme.of(context).colorScheme.error;

  static Color themeSameColor({required BuildContext context}) =>
      Theme.of(context).brightness == Brightness.light
      ? Colors.white
      : Colors.black;

  static Color themeReverseColor({required BuildContext context}) =>
      Theme.of(context).colorScheme.onSurface;

  static Color backgroundColor({required BuildContext context}) =>
      Theme.of(context).colorScheme.surface;

  static Color oldPriceColor({required BuildContext context}) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  static Color homeScreenShapeColor({required BuildContext context}) =>
      Theme.of(context).colorScheme.primaryContainer;
}
