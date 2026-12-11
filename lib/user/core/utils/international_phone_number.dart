import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Parses a national phone number for the selected country and returns its
/// canonical E.164 representation only when it is a valid mobile number.
abstract final class InternationalPhoneNumber {
  static PhoneNumber? parseMobile({
    required String value,
    required String countryCode,
  }) {
    final String digits = normalizeDigits(value);
    if (digits.isEmpty || !RegExp(r'^\d+$').hasMatch(digits)) return null;

    final IsoCode? isoCode = isoCodeConversionMap[countryCode.toUpperCase()];
    if (isoCode == null) return null;

    try {
      final PhoneNumber phoneNumber = PhoneNumber.parse(
        digits,
        callerCountry: isoCode,
      );
      if (phoneNumber.isoCode != isoCode ||
          !phoneNumber.isValid(type: PhoneNumberType.mobile)) {
        return null;
      }
      return phoneNumber;
    } on PhoneNumberException {
      return null;
    }
  }

  static String normalizeDigits(String value) =>
      value.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (Match match) {
        final int codeUnit = match.group(0)!.codeUnitAt(0);
        final int digit = codeUnit >= 0x06F0
            ? codeUnit - 0x06F0
            : codeUnit - 0x0660;
        return digit.toString();
      });
}
