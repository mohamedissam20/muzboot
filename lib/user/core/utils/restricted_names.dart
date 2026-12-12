import 'package:flutter/services.dart';

class RestrictedNames extends TextInputFormatter {
  final RegExp nameRegex = RegExp(
    r"^[a-zA-Z\u0621-\u063A\u0641-\u064A\u066E-\u066F\u0671-\u06D3\u06D5\u06E5-\u06E6\u06EE-\u06EF\u06FA-\u06FC\u06FF\u064B-\u065F\u0670\u06D6-\u06ED '-]+$",
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (nameRegex.hasMatch(newValue.text) || newValue.text.isEmpty) {
      return newValue;
    }
    return oldValue;
  }
}
