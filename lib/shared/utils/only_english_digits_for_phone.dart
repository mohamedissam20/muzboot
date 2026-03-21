import 'package:flutter/services.dart';

class OnlyEnglishDigitsForPhone extends TextInputFormatter {
  final int maxValue;

  OnlyEnglishDigitsForPhone({required this.maxValue});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Allow only digits and limit to maxValue characters
    final regex = RegExp(r'^\d*$');
    if (!regex.hasMatch(newValue.text) || newValue.text.length > maxValue) {
      return oldValue;
    }
    return newValue;
  }
}
