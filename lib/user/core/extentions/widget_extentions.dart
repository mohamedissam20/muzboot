import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';

extension WidgetExtentions on Widget {
  Widget printWidgetName({required String widgetName}) => Builder(
    builder: (_) {
      developer.log("building $widgetName");
      return this;
    },
  );
}
