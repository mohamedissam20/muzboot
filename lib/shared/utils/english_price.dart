import 'package:flutter/services.dart';

class EnglishPrices extends TextInputFormatter {
  final RegExp decimalRegex = RegExp(r'^\d*(\.)?\d*$');



  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (decimalRegex.hasMatch(newValue.text) || newValue.text.isEmpty) {
      return newValue;
    }
    return oldValue;
  }
}