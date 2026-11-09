import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_numbers_parser/metadata.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';
import 'package:shopping/user/core/utils/only_english_digits_for_phone.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/custom_country_picker_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/helpers.dart';

void main() {
  group('international mobile numbers', () {
    test(
      'canonicalizes Egyptian national numbers with or without trunk zero',
      () {
        final withTrunk = InternationalPhoneNumber.parseMobile(
          value: '01089756212',
          countryCode: 'EG',
        );
        final withoutTrunk = InternationalPhoneNumber.parseMobile(
          value: '1089756212',
          countryCode: 'EG',
        );

        expect(withTrunk?.international, '+201089756212');
        expect(withoutTrunk?.international, '+201089756212');
      },
    );

    test('normalizes Arabic and Persian digits before parsing', () {
      final arabicIndic = InternationalPhoneNumber.parseMobile(
        value: '٠١٠٨٩٧٥٦٢١٢',
        countryCode: 'EG',
      );
      final persian = InternationalPhoneNumber.parseMobile(
        value: '۰۱۰۸۹۷۵۶۲۱۲',
        countryCode: 'EG',
      );

      expect(arabicIndic?.international, '+201089756212');
      expect(persian?.international, '+201089756212');
    });

    test('rejects malformed, unsupported and non-mobile Egyptian numbers', () {
      expect(
        InternationalPhoneNumber.parseMobile(value: '', countryCode: 'EG'),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(value: 'abc', countryCode: 'EG'),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(
          value: '0101234567',
          countryCode: 'EG',
        ),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(
          value: metadataExamplesByIsoCode[IsoCode.EG]!.fixedLine,
          countryCode: 'EG',
        ),
        isNull,
      );
      expect(
        InternationalPhoneNumber.parseMobile(
          value: '01089756212',
          countryCode: 'ZZ',
        ),
        isNull,
      );
    });

    test('validates every supported country mobile example locally', () {
      final unsupportedCountryCodes = countries
          .where((country) => !isoCodeConversionMap.containsKey(country.code))
          .map((country) => country.code)
          .toList();
      expect(
        countriesWithPhoneMetadata.every(
          (country) => !unsupportedCountryCodes.contains(country.code),
        ),
        isTrue,
      );

      var checkedExamples = 0;
      for (final country in countriesWithPhoneMetadata) {
        final isoCode = isoCodeConversionMap[country.code]!;
        final example = metadataExamplesByIsoCode[isoCode]?.mobile ?? '';
        if (example.isEmpty) continue;

        final parsed = InternationalPhoneNumber.parseMobile(
          value: example,
          countryCode: country.code,
        );
        expect(
          parsed,
          isNotNull,
          reason:
              'Mobile metadata example did not validate for ${country.code}',
        );
        expect(parsed!.isoCode, isoCode);
        expect(parsed.international, matches(RegExp(r'^\+\d{7,15}$')));
        expect(
          parsed.international.startsWith('+${country.phoneCallingCode}'),
          isTrue,
          reason: 'Calling code metadata disagrees for ${country.code}',
        );
        checkedExamples++;
      }

      expect(checkedExamples, greaterThan(150));
    });

    test('picker countries all have mobile metadata and input capacity', () {
      final phoneCubit = PhoneFormFieldCubit(
        checkPhoneExistenceUseCase: CheckPhoneExistenceUseCase(
          repoAbstraction: _NoOpPhoneRepository(),
        ),
      );
      addTearDown(phoneCubit.close);

      for (final country in countries) {
        final isoCode = isoCodeConversionMap[country.code];
        final hasMobileMetadata =
            isoCode != null &&
            (metadataLengthsByIsoCode[isoCode]?.mobile.isNotEmpty ?? false);

        expect(
          countriesWithPhoneMetadata.contains(country),
          hasMobileMetadata,
          reason: 'Phone picker metadata eligibility for ${country.code}',
        );
      }

      for (final country in countriesWithPhoneMetadata) {
        final isoCode = isoCodeConversionMap[country.code]!;
        final mobileExample = metadataExamplesByIsoCode[isoCode]?.mobile ?? '';
        if (mobileExample.isEmpty) continue;

        expect(
          phoneCubit.maxInputLengthForCountry(country.code),
          greaterThanOrEqualTo(mobileExample.length),
          reason: 'Input limit blocks metadata example for ${country.code}',
        );
      }
    });

    test('picker displays canonical international calling codes', () {
      final phoneCubit = PhoneFormFieldCubit(
        checkPhoneExistenceUseCase: CheckPhoneExistenceUseCase(
          repoAbstraction: _NoOpPhoneRepository(),
        ),
      );
      addTearDown(phoneCubit.close);

      for (final country in countriesWithPhoneMetadata) {
        final isoCode = isoCodeConversionMap[country.code]!;
        expect(
          country.phoneCallingCode,
          metadataByIsoCode[isoCode]!.countryCode,
          reason: 'Incorrect international calling code for ${country.code}',
        );
      }

      final caymanIslands = countriesWithPhoneMetadata.singleWhere(
        (country) => country.code == 'KY',
      );
      phoneCubit.changePhoneCountry(country: caymanIslands);
      expect(phoneCubit.state.countryKey, '+1');
      expect(phoneCubit.state.countryCode, 'KY');
    });
  });

  group('phone input formatter', () {
    test('converts localized digits and strips common display separators', () {
      const oldValue = TextEditingValue.empty;
      final input = TextEditingValue(
        text: '٠١٠ ٨٩٧-٥٦٢١٢',
        selection: const TextSelection.collapsed(offset: 12),
      );
      final formatted = OnlyEnglishDigitsForPhone(
        maxValue: 11,
        countryDialCode: '+20',
      ).formatEditUpdate(oldValue, input);

      expect(formatted.text, '01089756212');
    });

    test(
      'accepts a pasted E.164 number only when its key matches selection',
      () {
        final formatter = OnlyEnglishDigitsForPhone(
          maxValue: 11,
          countryDialCode: '+20',
        );
        final pastedNumber = formatter.formatEditUpdate(
          TextEditingValue.empty,
          const TextEditingValue(
            text: '+201089756212',
            selection: TextSelection.collapsed(offset: 13),
          ),
        );
        final foreignNumber = formatter.formatEditUpdate(
          TextEditingValue.empty,
          const TextEditingValue(
            text: '+447700900123',
            selection: TextSelection.collapsed(offset: 13),
          ),
        );

        expect(pastedNumber.text, '1089756212');
        expect(foreignNumber, TextEditingValue.empty);
      },
    );

    test('accepts matching 00-prefixed numbers and strips separators', () {
      final formatted =
          OnlyEnglishDigitsForPhone(
            maxValue: 11,
            countryDialCode: '+44',
          ).formatEditUpdate(
            TextEditingValue.empty,
            const TextEditingValue(
              text: '0044 (7700) 900-123',
              selection: TextSelection.collapsed(offset: 18),
            ),
          );

      expect(formatted.text, '7700900123');
    });

    test(
      'rejects excess digits and letters without corrupting the old value',
      () {
        const oldValue = TextEditingValue(
          text: '01089756212',
          selection: TextSelection.collapsed(offset: 11),
        );
        final formatter = OnlyEnglishDigitsForPhone(
          maxValue: 11,
          countryDialCode: '+20',
        );

        expect(
          formatter.formatEditUpdate(
            oldValue,
            const TextEditingValue(
              text: '010897562123',
              selection: TextSelection.collapsed(offset: 12),
            ),
          ),
          oldValue,
        );
        expect(
          formatter.formatEditUpdate(
            oldValue,
            const TextEditingValue(
              text: '01089x56212',
              selection: TextSelection.collapsed(offset: 11),
            ),
          ),
          oldValue,
        );
      },
    );
  });

  test(
    'country picker searches by international key and translated name',
    () async {
      final cubit = CustomCountryPickerCubit();
      addTearDown(cubit.close);

      cubit.searchCountry('+44');
      expect(cubit.state.filteredCountries, isNotEmpty);
      expect(
        cubit.state.filteredCountries.every(
          (country) => country.phoneCallingCode.startsWith('44'),
        ),
        isTrue,
      );

      cubit.searchCountry('0044');
      expect(
        cubit.state.filteredCountries.every(
          (country) => country.phoneCallingCode.startsWith('44'),
        ),
        isTrue,
      );

      cubit.searchCountry('مصر', languageCode: 'ar');
      expect(cubit.state.filteredCountries.single.code, 'EG');

      cubit.resetSearch();
      expect(
        cubit.state.filteredCountries.length,
        countriesWithPhoneMetadata.length,
      );
    },
  );
}

class _NoOpPhoneRepository
    implements PhoneCheckAndSendVerificationRepositoryAbstraction {
  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => right(false);

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => right('000000');
}
