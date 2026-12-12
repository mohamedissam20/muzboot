import 'package:flutter_test/flutter_test.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/utils/contains_arabic.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';

void main() {
  group('containsArabic', () {
    test('detects Arabic letters and returns false for Latin-only text', () {
      expect(containsArabic('Shopping'), isFalse);
      expect(containsArabic('محمد'), isTrue);
      expect(containsArabic('Order ١٢'), isTrue);
    });
  });

  group('InternationalPhoneNumber', () {
    test('normalizes Arabic and Persian digits', () {
      expect(
        InternationalPhoneNumber.normalizeDigits('٠١۲٣٤٥٦٧٨٩'),
        '0123456789',
      );
    });

    test('parses a valid national mobile number with its country context', () {
      final PhoneNumber? phoneNumber = InternationalPhoneNumber.parseMobile(
        value: '01012345678',
        countryCode: 'EG',
      );

      expect(phoneNumber, isNotNull);
      expect(phoneNumber!.isoCode, IsoCode.EG);
      expect(phoneNumber.isValid(type: PhoneNumberType.mobile), isTrue);
    });

    test('rejects invalid numbers and unknown countries', () {
      expect(
        InternationalPhoneNumber.parseMobile(value: '123', countryCode: 'EG'),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(
          value: '01012345678',
          countryCode: 'ZZ',
        ),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(
          value: '+201012345678',
          countryCode: 'EG',
        ),
        isNull,
      );
    });
  });
}
