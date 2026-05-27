import 'package:flutter/material.dart';

extension WidgetExtentions on Widget{
  Widget printWidgetName({required String widgetName})=> Builder(
    builder: (_){
      print("building $widgetName");
      return this;
    },
  );
}