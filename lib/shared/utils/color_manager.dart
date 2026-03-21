import 'package:flutter/material.dart';

class ColorManager{
  static Color appMainColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Color(0xFFaf84fa);
    }
    else{
      return Color(0xFFc9b8e6);
    }
  }

  static Color appMainColorReverse({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Color(0xFFc9b8e6);
    }
    else{
      return Color(0xFFaf84fa);
    }
  }

  static Color grey({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.grey[400]!;
    }
    else{
      return Colors.grey[600]!;
    }
  }

  static Color error({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.red[800]!;
    }
    else{
      return Colors.red[200]!;
    }
  }

  static Color themeSameColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.white;
    }
    else{
      return Colors.black;
    }
  }

  static Color themeReverseColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.black;
    }
    else{
      return Colors.white;
    }
  }

  static Color backgroundColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.white;
    }
    else{
      return const Color(0xFF121212);
    }
  }

  static Color oldPriceColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return Colors.black;
    }
    else{
      return Colors.grey[800]!;
    }
  }

  static Color homeScreenShapeColor({required BuildContext context}){
    if(Theme.of(context).brightness == Brightness.light) {
      return const Color(0xFF725DD4);
    }
    else{
      return const Color(0xFF322240);
    }
  }
}