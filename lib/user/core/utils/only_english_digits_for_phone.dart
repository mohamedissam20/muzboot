import 'package:flutter/services.dart';

class OnlyEnglishDigitsForPhone extends TextInputFormatter {
  final int maxValue;
  final String? countryDialCode;

  OnlyEnglishDigitsForPhone({required this.maxValue, this.countryDialCode});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalizedText = _normalizePhoneInput(newValue.text);
    if (normalizedText == null) {
      return oldValue;
    }

    final dialDigits = countryDialCode?.replaceAll(RegExp(r'\D'), '');
    final nationalDigits = _nationalDigits(
      normalizedText,
      dialDigits: dialDigits,
    );
    if (nationalDigits == null) return oldValue;
    if (nationalDigits.length > maxValue) return oldValue;

    final selectionOffset = newValue.selection.extentOffset
        .clamp(0, newValue.text.length)
        .toInt();
    final normalizedPrefix = _normalizePhoneInput(
      newValue.text.substring(0, selectionOffset),
    );
    final prefixDigits = normalizedPrefix == null
        ? null
        : _nationalDigits(normalizedPrefix, dialDigits: dialDigits);
    final cursorOffset = (prefixDigits?.length ?? nationalDigits.length)
        .clamp(0, nationalDigits.length)
        .toInt();

    return newValue.copyWith(
      text: nationalDigits,
      selection: TextSelection.collapsed(offset: cursorOffset),
      composing: TextRange.empty,
    );
  }

  String? _normalizePhoneInput(String input) {
    final normalized = input
        .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
          final codeUnit = match.group(0)!.codeUnitAt(0);
          final digit = codeUnit >= 0x06F0
              ? codeUnit - 0x06F0
              : codeUnit - 0x0660;
          return digit.toString();
        })
        .replaceAll(RegExp(r'[\s().-]'), '');

    if (RegExp(r'^\+?\d*$').hasMatch(normalized)) return normalized;
    return null;
  }

  String? _nationalDigits(String normalized, {required String? dialDigits}) {
    var digits = normalized.replaceAll(RegExp(r'\D'), '');
    final hasInternationalPrefix =
        normalized.startsWith('+') || normalized.startsWith('00');
    if (!hasInternationalPrefix) return digits;

    if (normalized.startsWith('00')) digits = digits.substring(2);
    if (dialDigits == null ||
        dialDigits.isEmpty ||
        !digits.startsWith(dialDigits)) {
      return null;
    }
    return digits.substring(dialDigits.length);
  }
}
