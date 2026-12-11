import 'package:flutter/services.dart';

class EmailTextInputFormatter extends TextInputFormatter {
  // Allowed characters:
  // English letters, numbers, @, ., _, %, +, and -
  final RegExp emailRegex = RegExp(r'^[a-zA-Z0-9@._%+-]+$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (emailRegex.hasMatch(newValue.text) || newValue.text.isEmpty) {
      return newValue; // Accept the new input
    } else {
      return oldValue; // Keep the previous valid input
    }
  }
}
