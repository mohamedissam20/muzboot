import 'package:flutter/services.dart';

class RestrictedNames extends TextInputFormatter {
  final RegExp _nameRegex = RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$');

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (_nameRegex.hasMatch(newValue.text) || newValue.text.isEmpty ) {
      return newValue; // Accept valid input
    }
    return oldValue; // Revert invalid input
  }
}
