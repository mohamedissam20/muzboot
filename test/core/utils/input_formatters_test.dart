import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/utils/email_text_input_formatter.dart';
import 'package:shopping/user/core/utils/english_price.dart';
import 'package:shopping/user/core/utils/is_valid_email.dart';
import 'package:shopping/user/core/utils/is_valid_phone.dart';
import 'package:shopping/user/core/utils/is_valid_price.dart';
import 'package:shopping/user/core/utils/only_english_digits_for_phone.dart';
import 'package:shopping/user/core/utils/restricted_names.dart';

void main() {
  group('EmailTextInputFormatter', () {
    final EmailTextInputFormatter formatter = EmailTextInputFormatter();

    test('accepts supported email characters and rejects other input', () {
      const TextEditingValue oldValue = TextEditingValue(text: 'user');
      const TextEditingValue validValue = TextEditingValue(
        text: 'user.name+tag@example.com',
      );
      const TextEditingValue invalidValue = TextEditingValue(
        text: 'user name@example.com',
      );

      expect(formatter.formatEditUpdate(oldValue, validValue), validValue);
      expect(formatter.formatEditUpdate(oldValue, invalidValue), oldValue);
      expect(
        formatter.formatEditUpdate(oldValue, const TextEditingValue()),
        const TextEditingValue(),
      );
    });
  });

  group('EnglishPrices and price validation', () {
    final EnglishPrices formatter = EnglishPrices();

    test('allows an in-progress decimal and blocks a second decimal point', () {
      const TextEditingValue oldValue = TextEditingValue(text: '12.');
      const TextEditingValue validValue = TextEditingValue(text: '12.5');
      const TextEditingValue invalidValue = TextEditingValue(text: '12.5.0');

      expect(formatter.formatEditUpdate(oldValue, validValue), validValue);
      expect(formatter.formatEditUpdate(oldValue, invalidValue), oldValue);
      expect(isValidPrice(price: '125.50'), isTrue);
      expect(isValidPrice(price: '0'), isFalse);
      expect(isValidPrice(price: '12.'), isFalse);
    });
  });

  group('RestrictedNames', () {
    final RestrictedNames formatter = RestrictedNames();

    test(
      'accepts English and Arabic names while rejecting digits and punctuation',
      () {
        const TextEditingValue oldValue = TextEditingValue(text: 'Mohamed');
        const TextEditingValue englishName = TextEditingValue(
          text: "O'Neil Smith",
        );
        const TextEditingValue arabicName = TextEditingValue(text: 'محمد أحمد');
        const TextEditingValue digits = TextEditingValue(text: 'محمد2');
        const TextEditingValue punctuation = TextEditingValue(
          text: 'محمد،أحمد',
        );
        const TextEditingValue multiline = TextEditingValue(text: 'محمد\nأحمد');

        expect(formatter.formatEditUpdate(oldValue, englishName), englishName);
        expect(formatter.formatEditUpdate(oldValue, arabicName), arabicName);
        expect(formatter.formatEditUpdate(oldValue, digits), oldValue);
        expect(formatter.formatEditUpdate(oldValue, punctuation), oldValue);
        expect(formatter.formatEditUpdate(oldValue, multiline), oldValue);
      },
    );
  });

  group('OnlyEnglishDigitsForPhone', () {
    test('normalizes Arabic digits and strips the selected country code', () {
      final OnlyEnglishDigitsForPhone formatter = OnlyEnglishDigitsForPhone(
        maxValue: 11,
        countryDialCode: '+20',
      );
      const TextEditingValue oldValue = TextEditingValue(text: '010');
      const TextEditingValue newValue = TextEditingValue(
        text: '+20 10١٢٣-٤٥٦٧٨',
        selection: TextSelection.collapsed(offset: 16),
      );

      final TextEditingValue result = formatter.formatEditUpdate(
        oldValue,
        newValue,
      );

      expect(result.text, '1012345678');
      expect(
        result.selection.extentOffset,
        inInclusiveRange(0, result.text.length),
      );
      expect(result.composing, TextRange.empty);
    });

    test(
      'rejects another country code and values beyond the allowed length',
      () {
        final OnlyEnglishDigitsForPhone formatter = OnlyEnglishDigitsForPhone(
          maxValue: 10,
          countryDialCode: '+20',
        );
        const TextEditingValue oldValue = TextEditingValue(text: '010');

        expect(
          formatter.formatEditUpdate(
            oldValue,
            const TextEditingValue(text: '+966501234567'),
          ),
          oldValue,
        );
        expect(
          formatter.formatEditUpdate(
            oldValue,
            const TextEditingValue(text: '01012345678'),
          ),
          oldValue,
        );
      },
    );
  });

  group('validators', () {
    test('validates email shape and exact or ranged phone lengths', () {
      expect(isValidEmail(email: 'person@example.com'), isTrue);
      expect(isValidEmail(email: 'person@example'), isFalse);
      expect(
        isValidPhone(value: '12345', isOneLength: true, theLength: 5),
        isTrue,
      );
      expect(
        isValidPhone(value: '1234', isOneLength: true, theLength: 5),
        isFalse,
      );
      expect(
        isValidPhone(
          value: '12345',
          isOneLength: false,
          minLength: 4,
          maxLength: 6,
        ),
        isTrue,
      );
      expect(
        isValidPhone(
          value: '12345',
          isOneLength: false,
          minLength: 7,
          maxLength: 6,
        ),
        isFalse,
      );
    });
  });
}
